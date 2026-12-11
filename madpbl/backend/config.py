"""
Application Configuration
Supports both SQLite (zero-config local prototype) and MySQL (production database).
"""
import os

BASE_DIR = os.path.abspath(os.path.dirname(__file__))

# Database Configuration
# Default to SQLite for immediate, zero-friction local running;
# Automatically switches to MySQL when DB_TYPE=mysql or MYSQL_HOST is provided.
DB_TYPE = os.environ.get("DB_TYPE", "sqlite").lower()

MYSQL_HOST = os.environ.get("MYSQL_HOST", "localhost")
MYSQL_PORT = int(os.environ.get("MYSQL_PORT", 3306))
MYSQL_USER = os.environ.get("MYSQL_USER", "root")
MYSQL_PASSWORD = os.environ.get("MYSQL_PASSWORD", "")
MYSQL_DB = os.environ.get("MYSQL_DB", "shelter_mental_health")

SQLITE_PATH = os.path.join(BASE_DIR, "shelter_mental_health.db")

SECRET_KEY = os.environ.get("SECRET_KEY", "shelter-mental-health-ethical-key-2026")

# Safeguarding & Emergency Hotlines
EMERGENCY_CONTACTS = {
    "childline": {
        "name": "National Childline (24/7 Toll-Free)",
        "number": "1098",
        "description": "Emergency child protection & rescue helpline"
    },
    "tele_manas": {
        "name": "Tele-MANAS Mental Health Helpline",
        "number": "14416 / 1800-891-4416",
        "description": "National tele-mental health assistance & counselling"
    },
    "kiran": {
        "name": "KIRAN Mental Health Rehabilitation",
        "number": "1800-599-0019",
        "description": "24/7 mental health crisis support"
    },
    "shelter_desk": {
        "name": "On-Duty Shelter Child Protection Officer",
        "number": "+91-98765-43210",
        "description": "Immediate on-site emergency triage & escort"
    }
}
