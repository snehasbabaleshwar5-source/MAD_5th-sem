"""
Database Abstraction Layer
Supports SQLite and MySQL seamlessly with automatic schema migration and dictionary-like row access.
"""
import sqlite3
import json
from datetime import datetime
import os
from config import DB_TYPE, MYSQL_HOST, MYSQL_PORT, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DB, SQLITE_PATH

try:
    import pymysql
    from pymysql.cursors import DictCursor
    MYSQL_AVAILABLE = True
except ImportError:
    MYSQL_AVAILABLE = False


def get_db_connection():
    """Return an active database connection with dict-like row support."""
    if DB_TYPE == "mysql" and MYSQL_AVAILABLE:
        try:
            conn = pymysql.connect(
                host=MYSQL_HOST,
                port=MYSQL_PORT,
                user=MYSQL_USER,
                password=MYSQL_PASSWORD,
                database=MYSQL_DB,
                cursorclass=DictCursor,
                autocommit=True
            )
            return conn, "mysql"
        except Exception as e:
            print(f"[Database] MySQL connection failed ({e}), falling back to SQLite: {SQLITE_PATH}")
    
    # SQLite connection
    conn = sqlite3.connect(SQLITE_PATH)
    conn.row_factory = sqlite3.Row
    return conn, "sqlite"


def execute_query(query, params=(), fetch_one=False, fetch_all=False, commit=False):
    """Unified query executor handling both SQLite and MySQL param placeholders."""
    conn, db_type = get_db_connection()
    cursor = conn.cursor()
    
    # Adjust placeholders if needed: SQLite uses '?', MySQL uses '%s'
    if db_type == "mysql":
        formatted_query = query.replace("?", "%s")
    else:
        formatted_query = query

    try:
        cursor.execute(formatted_query, params)
        if commit:
            conn.commit()
            last_id = cursor.lastrowid
            return last_id

        if fetch_one:
            row = cursor.fetchone()
            if row is not None and db_type == "sqlite":
                return dict(row)
            return row

        if fetch_all:
            rows = cursor.fetchall()
            if db_type == "sqlite":
                return [dict(r) for r in rows]
            return rows

        return None
    finally:
        cursor.close()
        conn.close()


def init_db():
    """Initialize all necessary tables for the Mental Health Screening platform."""
    conn, db_type = get_db_connection()
    cursor = conn.cursor()

    is_mysql = (db_type == "mysql")
    auto_inc = "AUTO_INCREMENT" if is_mysql else "AUTOINCREMENT"
    text_type = "TEXT"
    json_type = "JSON" if is_mysql else "TEXT"

    queries = [
        f"""
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY {auto_inc},
            username VARCHAR(80) UNIQUE NOT NULL,
            email VARCHAR(120) UNIQUE NOT NULL,
            password_hash VARCHAR(255) NOT NULL,
            full_name VARCHAR(120) NOT NULL,
            role VARCHAR(40) NOT NULL, -- 'ngo_worker', 'counsellor', 'admin'
            organization VARCHAR(150) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS child_profiles (
            id INTEGER PRIMARY KEY {auto_inc},
            pseudonymous_id VARCHAR(50) UNIQUE NOT NULL,
            nickname VARCHAR(80),
            age INTEGER NOT NULL,
            age_group VARCHAR(20) NOT NULL, -- '6-9', '10-13', '14-17'
            gender VARCHAR(30) NOT NULL,
            shelter_location VARCHAR(120) NOT NULL,
            primary_language VARCHAR(50) DEFAULT 'English',
            notes {text_type},
            registered_by_user_id INTEGER,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS consent_records (
            id INTEGER PRIMARY KEY {auto_inc},
            child_id INTEGER NOT NULL,
            guardian_consent_given INTEGER DEFAULT 1,
            guardian_relationship VARCHAR(80) NOT NULL,
            guardian_notes {text_type},
            child_assent_given INTEGER DEFAULT 1,
            assent_method VARCHAR(50) DEFAULT 'simplified_visual',
            voluntary_acknowledged INTEGER DEFAULT 1,
            recorded_by_user_id INTEGER NOT NULL,
            recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS screening_results (
            id INTEGER PRIMARY KEY {auto_inc},
            child_id INTEGER NOT NULL,
            screening_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            age_group VARCHAR(20) NOT NULL,
            questionnaire_type VARCHAR(50) NOT NULL,
            raw_responses {text_type} NOT NULL,
            total_score INTEGER NOT NULL,
            max_score INTEGER NOT NULL,
            internalizing_score INTEGER DEFAULT 0,
            externalizing_score INTEGER DEFAULT 0,
            attention_score INTEGER DEFAULT 0,
            trauma_safety_score INTEGER DEFAULT 0,
            risk_level VARCHAR(30) NOT NULL, -- 'Low', 'Moderate', 'High'
            is_at_risk INTEGER DEFAULT 0,
            safety_flags {text_type},
            ai_summary {text_type},
            clinical_disclaimer {text_type},
            screened_by_user_id INTEGER NOT NULL
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS counsellor_referrals (
            id INTEGER PRIMARY KEY {auto_inc},
            child_id INTEGER NOT NULL,
            screening_id INTEGER NOT NULL,
            priority VARCHAR(30) NOT NULL, -- 'Moderate', 'High', 'Emergency'
            status VARCHAR(30) DEFAULT 'pending', -- 'pending', 'scheduled', 'completed', 'cancelled'
            assigned_counsellor_id INTEGER,
            scheduled_date VARCHAR(50),
            referral_notes {text_type},
            clinical_action_plan {text_type},
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS emotional_support_sessions (
            id INTEGER PRIMARY KEY {auto_inc},
            child_id INTEGER NOT NULL,
            session_start TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            mood_before VARCHAR(40),
            mood_after VARCHAR(40),
            coping_tool_used VARCHAR(80),
            journal_entry {text_type},
            notes {text_type}
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS chat_messages (
            id INTEGER PRIMARY KEY {auto_inc},
            session_id INTEGER,
            child_id INTEGER NOT NULL,
            sender VARCHAR(20) NOT NULL, -- 'child', 'ai'
            message {text_type} NOT NULL,
            sentiment VARCHAR(30) DEFAULT 'neutral',
            timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """,
        f"""
        CREATE TABLE IF NOT EXISTS follow_up_records (
            id INTEGER PRIMARY KEY {auto_inc},
            child_id INTEGER NOT NULL,
            previous_screening_id INTEGER,
            scheduled_date VARCHAR(50) NOT NULL,
            completed_date VARCHAR(50),
            status VARCHAR(30) DEFAULT 'pending', -- 'pending', 'completed', 'overdue'
            notes {text_type},
            assigned_worker_id INTEGER,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
        """
    ]

    for q in queries:
        cursor.execute(q)

    if not is_mysql:
        conn.commit()
    cursor.close()
    conn.close()
    print(f"[Database] Schema initialized successfully using {db_type.upper()}.")
