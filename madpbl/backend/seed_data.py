"""
Synthetic Data Generator for Prototype Demonstration
Seeds the database with:
- Default user accounts (NGO Worker, Counsellor, Admin)
- Diverse, realistic synthetic child profiles (protecting real identities via pseudonymous IDs)
- Consent & Assent records
- Clinically diverse screening results across Low, Moderate, and High risk classifications
- Counsellor referrals & follow-up tracking records
"""
import json
from werkzeug.security import generate_password_hash
from database import execute_query, init_db
from ai_engine import analyze_screening_responses


def seed_synthetic_database():
    """Populates the database with realistic demonstration data."""
    init_db()

    # 1. Seed Users
    users = [
        ("worker_priya", "worker@shelter.org", "Worker@123", "Priya Sharma", "ngo_worker", "Hope Children Shelter & Drop-in Center"),
        ("counsellor_arun", "counsellor@care.org", "Counsellor@123", "Dr. Arun Varma", "counsellor", "Child Mental Health Alliance"),
        ("admin_sarah", "admin@sheltercare.org", "Admin@123", "Sarah Jenkins", "admin", "Child Protection & Welfare Foundation")
    ]

    for username, email, pwd, name, role, org in users:
        existing = execute_query("SELECT id FROM users WHERE email = ?", (email,), fetch_one=True)
        if not existing:
            pwd_hash = generate_password_hash(pwd)
            execute_query(
                "INSERT INTO users (username, email, password_hash, full_name, role, organization) VALUES (?, ?, ?, ?, ?, ?)",
                (username, email, pwd_hash, name, role, org),
                commit=True
            )
    print("[Seed] User accounts seeded.")

    # Get worker & counsellor IDs
    worker = execute_query("SELECT id FROM users WHERE role = 'ngo_worker' LIMIT 1", fetch_one=True)
    counsellor = execute_query("SELECT id FROM users WHERE role = 'counsellor' LIMIT 1", fetch_one=True)
    worker_id = worker["id"] if worker else 1
    counsellor_id = counsellor["id"] if counsellor else 2

    # 2. Synthetic Child Profiles
    synthetic_children = [
        {
            "pseudo_id": "CH-2026-0101",
            "nickname": "Sunny",
            "age": 7,
            "age_group": "6-9",
            "gender": "male",
            "shelter": "Community Shelter North",
            "lang": "English",
            "notes": "Arrived with elder sibling last week. Enjoys drawing and color blocks.",
            "answers": {"q1": 0, "q2": 1, "q3": 0, "q4": 0, "q5": 1, "q6": 0, "q7": 0, "q8": 0},
            "obs": "Child appears receptive, smiling, interacts well with shelter staff."
        },
        {
            "pseudo_id": "CH-2026-0102",
            "nickname": "Star",
            "age": 8,
            "age_group": "6-9",
            "gender": "female",
            "shelter": "East River Youth Haven",
            "lang": "English",
            "notes": "Transitioned from railway platform transit shelter. Shows emotional distress when bedtime approaches.",
            "answers": {"q1": 2, "q2": 2, "q3": 2, "q4": 1, "q5": 1, "q6": 2, "q7": 1, "q8": 2},
            "obs": "Frequent night terrors reported by night caregiver; feels unsafe and cries often."
        },
        {
            "pseudo_id": "CH-2026-0103",
            "nickname": "Echo",
            "age": 11,
            "age_group": "10-13",
            "gender": "male",
            "shelter": "Railway Colony Safe Hub",
            "lang": "English",
            "notes": "Found working at market stall. Quiet, keeps head down during group circles.",
            "answers": {"q1": 1, "q2": 1, "q3": 1, "q4": 1, "q5": 2, "q6": 1, "q7": 1, "q8": 1, "q9": 1, "q10": 0},
            "obs": "Mild withdrawal and moderate irritability when asked about family background."
        },
        {
            "pseudo_id": "CH-2026-0104",
            "nickname": "River",
            "age": 12,
            "age_group": "10-13",
            "gender": "non_binary",
            "shelter": "Community Shelter North",
            "lang": "English",
            "notes": "Referred by street outreach team. High resilience in peer activities.",
            "answers": {"q1": 0, "q2": 0, "q3": 0, "q4": 0, "q5": 0, "q6": 0, "q7": 1, "q8": 0, "q9": 0, "q10": 0},
            "obs": "Well-adjusted, supportive of younger children in the dormitory."
        },
        {
            "pseudo_id": "CH-2026-0105",
            "nickname": "Phoenix",
            "age": 15,
            "age_group": "14-17",
            "gender": "female",
            "shelter": "Hope Transit Home for Girls",
            "lang": "English",
            "notes": "High distress, experienced street exploitation and loss of contact with relatives.",
            "answers": {"q1": 3, "q2": 3, "q3": 3, "q4": 2, "q5": 3, "q6": 2, "q7": 2, "q8": 3, "q9": 2},
            "obs": "Adolescent admitted feeling hopeless and expressing passive self-harm impulses during intake."
        },
        {
            "pseudo_id": "CH-2026-0106",
            "nickname": "Sky",
            "age": 16,
            "age_group": "14-17",
            "gender": "male",
            "shelter": "Railway Colony Safe Hub",
            "lang": "English",
            "notes": "Attends vocational carpentry module. Shows moderate anxiety regarding shelter transition deadline.",
            "answers": {"q1": 1, "q2": 1, "q3": 1, "q4": 1, "q5": 1, "q6": 2, "q7": 1, "q8": 0, "q9": 0},
            "obs": "Worried about employment and future independent shelter."
        }
    ]

    for ch in synthetic_children:
        existing_child = execute_query("SELECT id FROM child_profiles WHERE pseudonymous_id = ?", (ch["pseudo_id"],), fetch_one=True)
        if not existing_child:
            # Insert profile
            child_db_id = execute_query(
                """
                INSERT INTO child_profiles (pseudonymous_id, nickname, age, age_group, gender, shelter_location, primary_language, notes, registered_by_user_id)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (ch["pseudo_id"], ch["nickname"], ch["age"], ch["age_group"], ch["gender"], ch["shelter"], ch["lang"], ch["notes"], worker_id),
                commit=True
            )

            # Insert Consent Record
            execute_query(
                """
                INSERT INTO consent_records (child_id, guardian_consent_given, guardian_relationship, guardian_notes, child_assent_given, assent_method, voluntary_acknowledged, recorded_by_user_id)
                VALUES (?, 1, 'Shelter Case Worker', 'Legal guardian untraceable; shelter authorized guardian consent under juvenile welfare protocols.', 1, 'simplified_visual', 1, ?)
                """,
                (child_db_id, worker_id),
                commit=True
            )

            # Analyze Screening via AI Engine
            analysis = analyze_screening_responses(ch["age_group"], ch["answers"], ch["obs"])

            # Insert Screening Result
            screening_db_id = execute_query(
                """
                INSERT INTO screening_results (
                    child_id, age_group, questionnaire_type, raw_responses, total_score, max_score,
                    internalizing_score, externalizing_score, attention_score, trauma_safety_score,
                    risk_level, is_at_risk, safety_flags, ai_summary, clinical_disclaimer, screened_by_user_id
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    child_db_id, ch["age_group"], f"Questionnaire_{ch['age_group']}",
                    json.dumps(ch["answers"]), analysis["total_score"], analysis["max_score"],
                    analysis["internalizing_score"], analysis["externalizing_score"],
                    analysis["attention_score"], analysis["trauma_safety_score"],
                    analysis["risk_level"], analysis["is_at_risk"],
                    json.dumps(analysis["safety_flags"]), analysis["ai_summary"],
                    analysis["clinical_disclaimer"], worker_id
                ),
                commit=True
            )

            # Flowchart Branch Handling:
            # If High or Moderate risk -> Refer to Counsellor
            if analysis["risk_level"] in ["High", "Moderate"]:
                priority = "Emergency" if analysis["risk_level"] == "High" else "Moderate"
                status = "scheduled" if analysis["risk_level"] == "Moderate" else "pending"
                sched_date = "2026-11-25 14:00" if status == "scheduled" else None
                notes = f"AI Automated Triage: {analysis['risk_level']} Risk. " + (
                    "URGENT SAFEGUARDING: Case flagged for immediate intervention." if analysis["risk_level"] == "High"
                    else "Scheduled for supportive 1-on-1 counseling session."
                )

                execute_query(
                    """
                    INSERT INTO counsellor_referrals (child_id, screening_id, priority, status, assigned_counsellor_id, scheduled_date, referral_notes, clinical_action_plan)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (child_db_id, screening_db_id, priority, status, counsellor_id, sched_date, notes, "Trauma-informed cognitive coping and safety planning"),
                    commit=True
                )

            # If Low Risk -> Provide Emotional Support Session
            else:
                execute_query(
                    """
                    INSERT INTO emotional_support_sessions (child_id, mood_before, mood_after, coping_tool_used, journal_entry, notes)
                    VALUES (?, 'neutral', 'happy', 'breathing', 'I drew a sunny mountain and did 3 calm breaths with Mimi!', 'Child expressed feeling much calmer after guided breathing.')
                    """,
                    (child_db_id,),
                    commit=True
                )

            # Follow-up Record
            execute_query(
                """
                INSERT INTO follow_up_records (child_id, previous_screening_id, scheduled_date, status, notes, assigned_worker_id)
                VALUES (?, ?, '2026-12-10', 'pending', 'Monthly longitudinal wellbeing check-in', ?)
                """,
                (child_db_id, screening_db_id, worker_id),
                commit=True
            )

    print("[Seed] Synthetic child profiles, screenings, referrals, and follow-ups generated.")


if __name__ == "__main__":
    seed_synthetic_database()
