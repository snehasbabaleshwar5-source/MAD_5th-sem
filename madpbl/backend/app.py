"""
Flask Web Application & REST API
AI-Powered Mental Health Screening and Support for Homeless Children
Implements the full 9-step Methodology & Flowchart.
"""
import os
import json
import random
from datetime import datetime
from functools import wraps
from flask import Flask, render_template, request, jsonify, session
from werkzeug.security import generate_password_hash, check_password_hash
from flask_cors import CORS

from config import SECRET_KEY, EMERGENCY_CONTACTS
from database import execute_query, init_db
from ai_engine import (
    QUESTIONNAIRES,
    analyze_screening_responses,
    get_chatbot_response
)

app = Flask(__name__, template_folder="templates", static_folder="static")
app.secret_key = SECRET_KEY
CORS(app)


# ==============================================================================
# AUTHENTICATION & ACCESS CONTROL HELPERS
# ==============================================================================

def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if "user_id" not in session:
            return jsonify({"error": "Unauthorized. Please log in."}), 401
        return f(*args, **kwargs)
    return decorated_function


def counsellor_or_admin_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if "user_id" not in session:
            return jsonify({"error": "Unauthorized. Please log in."}), 401
        if session.get("role") not in ["counsellor", "admin"]:
            return jsonify({"error": "Forbidden. Counsellor or Administrator privileges required."}), 403
        return f(*args, **kwargs)
    return decorated_function


# ==============================================================================
# WEB PAGES
# ==============================================================================

@app.route("/")
def index():
    """Serves the Single Page Application."""
    return render_template("index.html")


# ==============================================================================
# AUTHENTICATION APIS (STEP 1: Registration & Authentication)
# ==============================================================================

@app.route("/api/auth/login", methods=["POST"])
def login():
    data = request.get_json() or {}
    identifier = data.get("identifier", "").strip()
    password = data.get("password", "").strip()

    if not identifier or not password:
        return jsonify({"error": "Username/Email and Password are required."}), 400

    user = execute_query(
        "SELECT * FROM users WHERE email = ? OR username = ?",
        (identifier, identifier),
        fetch_one=True
    )

    if not user or not check_password_hash(user["password_hash"], password):
        return jsonify({"error": "Invalid credentials. Please check your username/password."}), 401

    session["user_id"] = user["id"]
    session["username"] = user["username"]
    session["role"] = user["role"]
    session["full_name"] = user["full_name"]
    session["organization"] = user["organization"]

    return jsonify({
        "message": "Login successful",
        "user": {
            "id": user["id"],
            "username": user["username"],
            "email": user["email"],
            "full_name": user["full_name"],
            "role": user["role"],
            "organization": user["organization"]
        }
    })


@app.route("/api/auth/register", methods=["POST"])
def register():
    data = request.get_json() or {}
    username = data.get("username", "").strip()
    email = data.get("email", "").strip()
    password = data.get("password", "").strip()
    full_name = data.get("full_name", "").strip()
    role = data.get("role", "ngo_worker").strip()
    organization = data.get("organization", "Shelter / NGO").strip()

    if not username or not email or not password or not full_name:
        return jsonify({"error": "All fields are required."}), 400

    if role not in ["ngo_worker", "counsellor", "admin"]:
        role = "ngo_worker"

    existing = execute_query("SELECT id FROM users WHERE email = ? OR username = ?", (email, username), fetch_one=True)
    if existing:
        return jsonify({"error": "A user with this email or username already exists."}), 409

    pwd_hash = generate_password_hash(password)
    user_id = execute_query(
        "INSERT INTO users (username, email, password_hash, full_name, role, organization) VALUES (?, ?, ?, ?, ?, ?)",
        (username, email, pwd_hash, full_name, role, organization),
        commit=True
    )

    return jsonify({
        "message": "User registered successfully",
        "user_id": user_id
    }), 201


@app.route("/api/auth/me", methods=["GET"])
def get_current_user():
    if "user_id" in session:
        return jsonify({
            "authenticated": True,
            "user": {
                "id": session["user_id"],
                "username": session["username"],
                "role": session["role"],
                "full_name": session["full_name"],
                "organization": session.get("organization", "")
            }
        })
    return jsonify({"authenticated": False})


@app.route("/api/auth/logout", methods=["POST"])
def logout():
    session.clear()
    return jsonify({"message": "Logged out successfully"})


# ==============================================================================
# CHILD PROFILE APIS (STEP 1: Register Child Profile with Unique ID)
# ==============================================================================

@app.route("/api/children", methods=["GET"])
@login_required
def get_children():
    """Returns all child profiles with their most recent screening risk level."""
    query = """
        SELECT 
            c.*,
            s.risk_level as latest_risk_level,
            s.total_score as latest_score,
            s.max_score as latest_max_score,
            s.screening_date as latest_screening_date,
            r.status as referral_status,
            r.priority as referral_priority
        FROM child_profiles c
        LEFT JOIN screening_results s ON s.id = (
            SELECT id FROM screening_results WHERE child_id = c.id ORDER BY id DESC LIMIT 1
        )
        LEFT JOIN counsellor_referrals r ON r.child_id = c.id AND r.status != 'completed'
        ORDER BY c.id DESC
    """
    children = execute_query(query, fetch_all=True)
    return jsonify({"children": children})


@app.route("/api/children/<int:child_id>", methods=["GET"])
@login_required
def get_child_detail(child_id):
    """Returns child profile, consent record, and complete screening/support history."""
    child = execute_query("SELECT * FROM child_profiles WHERE id = ?", (child_id,), fetch_one=True)
    if not child:
        return jsonify({"error": "Child profile not found."}), 404

    consent = execute_query("SELECT * FROM consent_records WHERE child_id = ? ORDER BY id DESC LIMIT 1", (child_id,), fetch_one=True)
    screenings = execute_query("SELECT * FROM screening_results WHERE child_id = ? ORDER BY id DESC", (child_id,), fetch_all=True)
    referrals = execute_query("SELECT * FROM counsellor_referrals WHERE child_id = ? ORDER BY id DESC", (child_id,), fetch_all=True)
    sessions = execute_query("SELECT * FROM emotional_support_sessions WHERE child_id = ? ORDER BY id DESC", (child_id,), fetch_all=True)
    follow_ups = execute_query("SELECT * FROM follow_up_records WHERE child_id = ? ORDER BY id DESC", (child_id,), fetch_all=True)

    # Parse JSON fields in screenings
    for s in screenings:
        try:
            s["raw_responses"] = json.loads(s["raw_responses"])
        except Exception:
            pass
        try:
            s["safety_flags"] = json.loads(s["safety_flags"])
        except Exception:
            pass

    return jsonify({
        "child": child,
        "consent": consent,
        "screenings": screenings,
        "referrals": referrals,
        "support_sessions": sessions,
        "follow_ups": follow_ups
    })


@app.route("/api/children", methods=["POST"])
@login_required
def register_child():
    """Registers a child profile with a generated pseudonymous Unique ID."""
    data = request.get_json() or {}
    age = data.get("age")
    nickname = data.get("nickname", "").strip() or "Little Star"
    gender = data.get("gender", "prefer_not_to_say")
    shelter = data.get("shelter_location", "").strip() or "Shelter Care Center"
    lang = data.get("primary_language", "English")
    notes = data.get("notes", "")

    if not age:
        return jsonify({"error": "Age is required to determine the appropriate screening protocol."}), 400

    try:
        age = int(age)
    except ValueError:
        return jsonify({"error": "Age must be a valid number."}), 400

    # Age Group determination
    if age < 10:
        age_group = "6-9"
    elif age < 14:
        age_group = "10-13"
    else:
        age_group = "14-17"

    # Generate Pseudonymous Unique ID: CH-2026-XXXX
    year = datetime.now().year
    rand_suffix = random.randint(1000, 9999)
    pseudo_id = f"CH-{year}-{rand_suffix}"

    user_id = session.get("user_id", 1)

    child_id = execute_query(
        """
        INSERT INTO child_profiles (pseudonymous_id, nickname, age, age_group, gender, shelter_location, primary_language, notes, registered_by_user_id)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (pseudo_id, nickname, age, age_group, gender, shelter, lang, notes, user_id),
        commit=True
    )

    return jsonify({
        "message": "Child registered successfully with secure pseudonymous ID.",
        "child_id": child_id,
        "pseudonymous_id": pseudo_id,
        "age_group": age_group,
        "nickname": nickname
    }), 201


# ==============================================================================
# CONSENT & ETHICAL SAFEGUARDS APIS (STEP 2)
# ==============================================================================

@app.route("/api/consent", methods=["POST"])
@login_required
def record_consent():
    """Records guardian consent and child assent with ethical safeguard affirmations."""
    data = request.get_json() or {}
    child_id = data.get("child_id")
    guardian_consent = 1 if data.get("guardian_consent_given", True) else 0
    guardian_rel = data.get("guardian_relationship", "Shelter Case Worker")
    guardian_notes = data.get("guardian_notes", "")
    child_assent = 1 if data.get("child_assent_given", True) else 0
    assent_method = data.get("assent_method", "simplified_visual")
    voluntary = 1 if data.get("voluntary_acknowledged", True) else 0

    if not child_id:
        return jsonify({"error": "Child ID is required."}), 400

    if not guardian_consent or not child_assent or not voluntary:
        return jsonify({"error": "Both Guardian Consent and Child Voluntary Assent are ethically mandatory before screening."}), 400

    user_id = session.get("user_id", 1)

    consent_id = execute_query(
        """
        INSERT INTO consent_records (child_id, guardian_consent_given, guardian_relationship, guardian_notes, child_assent_given, assent_method, voluntary_acknowledged, recorded_by_user_id)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (child_id, guardian_consent, guardian_rel, guardian_notes, child_assent, assent_method, voluntary, user_id),
        commit=True
    )

    return jsonify({
        "message": "Consent & Assent verified and recorded under safeguarding guidelines.",
        "consent_id": consent_id
    }), 201


# ==============================================================================
# MENTAL HEALTH SCREENING & AI ANALYSIS APIS (STEPS 3, 4 & 5)
# ==============================================================================

@app.route("/api/questionnaire/<age_group>", methods=["GET"])
@login_required
def get_questionnaire(age_group):
    """Retrieves the developmentally appropriate questionnaire."""
    if age_group not in QUESTIONNAIRES:
        age_group = "10-13"
    return jsonify(QUESTIONNAIRES[age_group])


@app.route("/api/screenings", methods=["POST"])
@login_required
def submit_screening():
    """
    Step 3, 4 & 5: Conduct Screening, AI Analysis, Risk Assessment & Flowchart Decision.
    Diverges into:
    - Low Risk: AI Emotional Support Chatbot & Coping Activities
    - Moderate Risk: Counsellor Referral & Scheduled Session
    - High Risk: Immediate Safeguarding Alert & Crisis Protocol
    """
    data = request.get_json() or {}
    child_id = data.get("child_id")
    age_group = data.get("age_group", "10-13")
    responses = data.get("responses", {})
    observations = data.get("observations", "")

    if not child_id:
        return jsonify({"error": "Child ID is required."}), 400

    # Ensure consent has been recorded
    consent = execute_query("SELECT id FROM consent_records WHERE child_id = ?", (child_id,), fetch_one=True)
    if not consent:
        return jsonify({"error": "Ethical Safeguard Error: Mandatory guardian consent and child assent must be recorded prior to screening."}), 403

    user_id = session.get("user_id", 1)

    # 4. AI-Based Analysis & 5. Risk Assessment
    analysis = analyze_screening_responses(age_group, responses, observations)

    # 8. Data Storage & Privacy: Save screening in database
    screening_id = execute_query(
        """
        INSERT INTO screening_results (
            child_id, age_group, questionnaire_type, raw_responses, total_score, max_score,
            internalizing_score, externalizing_score, attention_score, trauma_safety_score,
            risk_level, is_at_risk, safety_flags, ai_summary, clinical_disclaimer, screened_by_user_id
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            child_id, age_group, f"Questionnaire_{age_group}",
            json.dumps(responses), analysis["total_score"], analysis["max_score"],
            analysis["internalizing_score"], analysis["externalizing_score"],
            analysis["attention_score"], analysis["trauma_safety_score"],
            analysis["risk_level"], analysis["is_at_risk"],
            json.dumps(analysis["safety_flags"]), analysis["ai_summary"],
            analysis["clinical_disclaimer"], user_id
        ),
        commit=True
    )

    # Decision Making based on Flow Chart
    risk_level = analysis["risk_level"]
    next_step = {}

    if risk_level == "High":
        # Yes (High Risk): Immediate Support & Safeguarding Protocol
        # Create an emergency referral
        referral_notes = f"EMERGENCY SAFEGUARDING ALERT: High risk screening (Score: {analysis['total_score']}/{analysis['max_score']}). Flags: {', '.join(analysis['safety_flags'])}"
        ref_id = execute_query(
            """
            INSERT INTO counsellor_referrals (child_id, screening_id, priority, status, referral_notes, clinical_action_plan)
            VALUES (?, ?, 'Emergency', 'pending', ?, 'Immediate crisis stabilization, safety planning, and supervisor notification')
            """,
            (child_id, screening_id, referral_notes),
            commit=True
        )

        next_step = {
            "type": "immediate_support",
            "title": "🚨 URGENT: High Risk Safeguarding Protocol Activated",
            "message": "Immediate human-in-the-loop intervention required. Connect child with counsellor or on-site supervisor immediately.",
            "emergency_contacts": EMERGENCY_CONTACTS,
            "referral_id": ref_id,
            "checklist": [
                "1. Keep child in a calm, safe, and supervised shelter environment.",
                "2. Immediately inform the on-duty Shelter Child Protection Officer.",
                "3. Contact National Childline (1098) or Tele-MANAS (14416) if crisis intervention is required.",
                "4. Do not leave the child unattended."
            ]
        }

    elif risk_level == "Moderate":
        # Yes (Moderate Risk): Refer to Counsellor
        counsellor = execute_query("SELECT id FROM users WHERE role = 'counsellor' LIMIT 1", fetch_one=True)
        counsellor_id = counsellor["id"] if counsellor else None

        ref_id = execute_query(
            """
            INSERT INTO counsellor_referrals (child_id, screening_id, priority, status, assigned_counsellor_id, referral_notes, clinical_action_plan)
            VALUES (?, ?, 'Moderate', 'pending', ?, 'Moderate emotional/behavioral symptoms identified. Routine counselling recommended within 48-72h.', 'Supportive counseling & resilience building')
            """,
            (child_id, screening_id, counsellor_id),
            commit=True
        )

        next_step = {
            "type": "counsellor_referral",
            "title": "📋 Refer to Counsellor",
            "message": "Moderate distress detected. A counselling referral ticket has been opened. Please schedule a supportive 1-on-1 session.",
            "referral_id": ref_id,
            "assigned_counsellor_id": counsellor_id
        }

    else:
        # No (Low Risk): Provide Emotional Support (AI Chatbot & Coping Activities)
        next_step = {
            "type": "emotional_support",
            "title": "🌱 Provide Emotional Support (AI Chatbot)",
            "message": "Low acute distress. Child is encouraged to explore supportive conversations, guided breathing, and feelings journaling with Mimi.",
            "activities": ["Calm Breathing Bubble (4-7-8)", "Feelings Journal", "5-4-3-2-1 Grounding Game", "Daily Affirmations"]
        }

    # Automatically log follow-up tracking date (Step 9)
    # 14 days for moderate/high risk, 30 days for low risk
    days = 14 if analysis["is_at_risk"] else 30
    execute_query(
        """
        INSERT INTO follow_up_records (child_id, previous_screening_id, scheduled_date, status, notes, assigned_worker_id)
        VALUES (?, ?, DATE('now', '+' || ? || ' days'), 'pending', 'Routine longitudinal monitoring', ?)
        """,
        (child_id, screening_id, str(days), user_id),
        commit=True
    )

    return jsonify({
        "message": "Screening evaluated and recorded successfully.",
        "screening_id": screening_id,
        "analysis": analysis,
        "next_step": next_step
    }), 201


# ==============================================================================
# AI EMOTIONAL SUPPORT CHATBOT APIS (STEP 6)
# ==============================================================================

@app.route("/api/chat/message", methods=["POST"])
@login_required
def chat_with_mimi():
    """Child-friendly AI companion dialogue endpoint."""
    data = request.get_json() or {}
    child_id = data.get("child_id")
    message = data.get("message", "").strip()

    if not child_id or not message:
        return jsonify({"error": "Child ID and message are required."}), 400

    child = execute_query("SELECT nickname FROM child_profiles WHERE id = ?", (child_id,), fetch_one=True)
    nickname = child["nickname"] if child and child["nickname"] else "friend"

    # Save child message
    execute_query(
        "INSERT INTO chat_messages (child_id, sender, message) VALUES (?, 'child', ?)",
        (child_id, message),
        commit=True
    )

    # Generate empathetic AI response
    ai_result = get_chatbot_response(message, child_nickname=nickname)

    # Save AI message
    execute_query(
        "INSERT INTO chat_messages (child_id, sender, message) VALUES (?, 'ai', ?)",
        (child_id, ai_result["reply"]),
        commit=True
    )

    return jsonify(ai_result)


@app.route("/api/support-session", methods=["POST"])
@login_required
def log_support_session():
    """Logs completion of an interactive coping activity (breathing, journaling, grounding)."""
    data = request.get_json() or {}
    child_id = data.get("child_id")
    tool = data.get("coping_tool_used", "chat")
    mood_before = data.get("mood_before", "neutral")
    mood_after = data.get("mood_after", "calm")
    journal_entry = data.get("journal_entry", "")
    notes = data.get("notes", "")

    if not child_id:
        return jsonify({"error": "Child ID is required."}), 400

    sess_id = execute_query(
        """
        INSERT INTO emotional_support_sessions (child_id, mood_before, mood_after, coping_tool_used, journal_entry, notes)
        VALUES (?, ?, ?, ?, ?, ?)
        """,
        (child_id, mood_before, mood_after, tool, journal_entry, notes),
        commit=True
    )

    return jsonify({
        "message": "Emotional support activity recorded.",
        "session_id": sess_id
    }), 201


# ==============================================================================
# COUNSELLOR DASHBOARD & REFERRAL APIS (STEP 7, 8, 9)
# ==============================================================================

@app.route("/api/dashboard/stats", methods=["GET"])
@login_required
def get_dashboard_stats():
    """Returns aggregated data for Chart.js and Counsellor Dashboard widgets."""
    # Total children
    tot_children = execute_query("SELECT COUNT(*) as count FROM child_profiles", fetch_one=True)["count"]

    # Screenings count
    tot_screenings = execute_query("SELECT COUNT(*) as count FROM screening_results", fetch_one=True)["count"]

    # Risk breakdown
    low_count = execute_query("SELECT COUNT(*) as count FROM screening_results WHERE risk_level = 'Low'", fetch_one=True)["count"]
    mod_count = execute_query("SELECT COUNT(*) as count FROM screening_results WHERE risk_level = 'Moderate'", fetch_one=True)["count"]
    high_count = execute_query("SELECT COUNT(*) as count FROM screening_results WHERE risk_level = 'High'", fetch_one=True)["count"]

    # Referrals breakdown
    pending_refs = execute_query("SELECT COUNT(*) as count FROM counsellor_referrals WHERE status = 'pending'", fetch_one=True)["count"]
    scheduled_refs = execute_query("SELECT COUNT(*) as count FROM counsellor_referrals WHERE status = 'scheduled'", fetch_one=True)["count"]
    completed_refs = execute_query("SELECT COUNT(*) as count FROM counsellor_referrals WHERE status = 'completed'", fetch_one=True)["count"]

    # Age group distribution
    age_groups = {
        "6-9": execute_query("SELECT COUNT(*) as count FROM child_profiles WHERE age_group = '6-9'", fetch_one=True)["count"],
        "10-13": execute_query("SELECT COUNT(*) as count FROM child_profiles WHERE age_group = '10-13'", fetch_one=True)["count"],
        "14-17": execute_query("SELECT COUNT(*) as count FROM child_profiles WHERE age_group = '14-17'", fetch_one=True)["count"]
    }

    # Symptom Domain Averages for Radar Chart
    domain_avgs = execute_query(
        """
        SELECT 
            AVG(internalizing_score) as avg_internalizing,
            AVG(externalizing_score) as avg_externalizing,
            AVG(attention_score) as avg_attention,
            AVG(trauma_safety_score) as avg_trauma_safety
        FROM screening_results
        """,
        fetch_one=True
    ) or {}

    # Urgent cases needing immediate attention
    urgent_cases = execute_query(
        """
        SELECT r.*, c.pseudonymous_id, c.nickname, c.age, c.age_group, c.shelter_location, s.total_score, s.max_score
        FROM counsellor_referrals r
        JOIN child_profiles c ON c.id = r.child_id
        JOIN screening_results s ON s.id = r.screening_id
        WHERE r.priority = 'Emergency' AND r.status != 'completed'
        ORDER BY r.id DESC
        """,
        fetch_all=True
    )

    return jsonify({
        "total_children": tot_children,
        "total_screenings": tot_screenings,
        "risk_breakdown": {
            "Low": low_count,
            "Moderate": mod_count,
            "High": high_count
        },
        "referral_stats": {
            "pending": pending_refs,
            "scheduled": scheduled_refs,
            "completed": completed_refs
        },
        "age_distribution": age_groups,
        "symptom_averages": {
            "Internalizing": round(domain_avgs.get("avg_internalizing") or 0, 1),
            "Externalizing": round(domain_avgs.get("avg_externalizing") or 0, 1),
            "Attention": round(domain_avgs.get("avg_attention") or 0, 1),
            "Trauma & Safety": round(domain_avgs.get("avg_trauma_safety") or 0, 1)
        },
        "urgent_cases": urgent_cases
    })


@app.route("/api/referrals", methods=["GET"])
@login_required
def get_referrals():
    """Lists all counsellor referrals with full child and screening context."""
    query = """
        SELECT 
            r.*,
            c.pseudonymous_id,
            c.nickname,
            c.age,
            c.age_group,
            c.shelter_location,
            s.total_score,
            s.max_score,
            s.risk_level,
            s.ai_summary,
            u.full_name as assigned_counsellor_name
        FROM counsellor_referrals r
        JOIN child_profiles c ON c.id = r.child_id
        JOIN screening_results s ON s.id = r.screening_id
        LEFT JOIN users u ON u.id = r.assigned_counsellor_id
        ORDER BY CASE WHEN r.priority = 'Emergency' THEN 0 ELSE 1 END, r.id DESC
    """
    referrals = execute_query(query, fetch_all=True)
    return jsonify({"referrals": referrals})


@app.route("/api/referrals/<int:referral_id>", methods=["PUT"])
@login_required
def update_referral(referral_id):
    """Updates referral schedule, assigned counsellor, notes, or marks it completed."""
    data = request.get_json() or {}
    status = data.get("status")
    assigned_counsellor_id = data.get("assigned_counsellor_id")
    scheduled_date = data.get("scheduled_date")
    notes = data.get("referral_notes")
    plan = data.get("clinical_action_plan")

    updates = []
    params = []

    if status:
        updates.append("status = ?")
        params.append(status)
    if assigned_counsellor_id:
        updates.append("assigned_counsellor_id = ?")
        params.append(assigned_counsellor_id)
    if scheduled_date:
        updates.append("scheduled_date = ?")
        params.append(scheduled_date)
    if notes:
        updates.append("referral_notes = ?")
        params.append(notes)
    if plan:
        updates.append("clinical_action_plan = ?")
        params.append(plan)

    if not updates:
        return jsonify({"error": "No update fields provided."}), 400

    updates.append("updated_at = CURRENT_TIMESTAMP")
    params.append(referral_id)

    query = f"UPDATE counsellor_referrals SET {', '.join(updates)} WHERE id = ?"
    execute_query(query, tuple(params), commit=True)

    return jsonify({"message": "Referral record updated successfully."})


@app.route("/api/follow-ups", methods=["GET"])
@login_required
def get_follow_ups():
    """Lists longitudinal follow-up monitoring records."""
    query = """
        SELECT f.*, c.pseudonymous_id, c.nickname, c.age, c.shelter_location
        FROM follow_up_records f
        JOIN child_profiles c ON c.id = f.child_id
        ORDER BY f.scheduled_date ASC
    """
    follow_ups = execute_query(query, fetch_all=True)
    return jsonify({"follow_ups": follow_ups})


@app.route("/api/emergency-contacts", methods=["GET"])
def get_emergency_contacts():
    """Returns emergency hotlines & child protection contacts."""
    return jsonify({"emergency_contacts": EMERGENCY_CONTACTS})


# ==============================================================================
# MAIN ENTRYPOINT
# ==============================================================================

if __name__ == "__main__":
    init_db()
    # Runs on port 5000
    app.run(host="0.0.0.0", port=5000, debug=True)
