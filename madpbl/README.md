# AI-Powered Mental Health Screening and Support for Homeless Children

> **Project Architecture & Methodology Implementation**  
> Developed for Problem-Based Learning (MAD PBL) according to the system specification, clinical flow chart, and 9-pillar methodology.

---

## 🌟 Executive Summary

Children and adolescents experiencing homelessness or living in transitional shelters face severe psychosocial adversity, chronic trauma, and high barriers to mental healthcare. This platform provides an **AI-assisted, trauma-informed, ethical mental health screening and supportive triage system** designed specifically for low-resource NGO shelters, drop-in centers, and street outreach workers.

---

## 🗺️ Methodology to Codebase Mapping

| # | Methodology Pillar | Core Responsibilities & Safeguards | Implementation Source |
|---|---|---|---|
| **1** | **User Registration & Authentication** | Role-Based Access Control (`ngo_worker`, `counsellor`, `admin`), password hashing, secure sessions | [`backend/app.py`](file:///d:/MAD/madpbl/backend/app.py), [`backend/database.py`](file:///d:/MAD/madpbl/backend/database.py) |
| **2** | **Consent and Ethical Safeguards** | Verified guardian/caseworker legal consent, plain-language child assent, voluntary participation without coercion | [`backend/static/js/app.js`](file:///d:/MAD/madpbl/backend/static/js/app.js), [`backend/templates/index.html`](file:///d:/MAD/madpbl/backend/templates/index.html) |
| **3** | **Mental Health Screening** | Developmentally calibrated questionnaires for 3 age brackets (`6–9`, `10–13`, `14–17`) with emoji & visual aids | [`backend/ai_engine.py`](file:///d:/MAD/madpbl/backend/ai_engine.py), [`lib/main.dart`](file:///d:/MAD/madpbl/lib/main.dart) |
| **4** | **AI-Based Analysis** | Multi-domain scoring (Internalizing, Externalizing, Attention, Trauma/Safety) + NLP sentiment analysis on field notes | [`backend/ai_engine.py`](file:///d:/MAD/madpbl/backend/ai_engine.py) |
| **5** | **Risk Assessment & Decision** | Triage into **Low Risk**, **Moderate Risk**, or **High Risk**; automated routing according to flow chart | [`backend/app.py`](file:///d:/MAD/madpbl/backend/app.py), [`backend/ai_engine.py`](file:///d:/MAD/madpbl/backend/ai_engine.py) |
| **6** | **AI-Powered Emotional Support** | Child-friendly companion chatbot (**Mimi the Owl**), 4-7-8 breathing bubble, feelings journal, 5-4-3-2-1 grounding | [`backend/static/js/chatbot.js`](file:///d:/MAD/madpbl/backend/static/js/chatbot.js), [`lib/main.dart`](file:///d:/MAD/madpbl/lib/main.dart) |
| **7** | **Counsellor Referral & Intervention** | Automated referral ticket generation, scheduling interface, immediate high-risk safeguarding alerts | [`backend/static/js/dashboard.js`](file:///d:/MAD/madpbl/backend/static/js/dashboard.js), [`backend/app.py`](file:///d:/MAD/madpbl/backend/app.py) |
| **8** | **Data Storage and Privacy** | Dual MySQL & SQLite database abstraction, strictly pseudonymous IDs (`CH-2026-XXXX`), zero PII exposure | [`backend/database.py`](file:///d:/MAD/madpbl/backend/database.py), [`backend/config.py`](file:///d:/MAD/madpbl/backend/config.py) |
| **9** | **Monitoring and Evaluation** | Chart.js visual analytics (risk distribution, age vulnerability, radar symptom breakdown), follow-up tracking, synthetic data | [`backend/static/js/dashboard.js`](file:///d:/MAD/madpbl/backend/static/js/dashboard.js), [`backend/seed_data.py`](file:///d:/MAD/madpbl/backend/seed_data.py) |

---

## 🔀 Decision Flow Chart

```
                        [Start]
                           │
             [Login: NGO Worker / Counsellor]
                           │
            [Register Child Profile (Unique ID)]
                           │
             [Obtain Consent / Child Assent]
                           │
        [Conduct Age-Appropriate Mental Health Screening]
                           │
              [AI Analysis & Clinical Scoring]
                           │
                 {Is the child at risk?}
                 /         │          \
      No (Low Risk)   Yes (Moderate)   Yes (High Risk)
            /              │                  \
  [Provide Emotional  [Refer to Counsellor]  [Immediate Safeguarding]
    Support (Mimi)]    • Notify Counsellor    • Alert Caseworker/Desk
  • 4-7-8 Breathing    • Schedule Session     • 24/7 Crisis Helplines
  • Feelings Journal   • Resilience Plan      • Safety Protocol Checklist
  • 5-4-3-2-1 Game         │                  /
            \              │                 /
             ▼             ▼                ▼
            [Save Results in Secure Database]
            (Score, AI Summary, Follow-up Date)
                           │
               [Longitudinal Follow-up]
             (Repeat Screening in 14-30 Days)
                           │
                         [End]
```

---

## 💻 System Architecture & Tech Stack

- **Frontend (Web)**: HTML5, CSS3, JavaScript (Vanilla ES6+), Chart.js for data visualization.
- **Frontend (Mobile)**: Flutter (Dart) Material 3 mobile application in [`lib/main.dart`](file:///d:/MAD/madpbl/lib/main.dart).
- **Backend Server**: Python 3.8+ with Flask and Flask-CORS.
- **Database**: Dual-engine support (SQLite zero-configuration default for instant demo + MySQL production support).
- **AI / NLP Engine**: Rule-based clinical domain scoring + keyword & sentiment NLP analysis + empathetic dialogue manager.
- **Security & Safeguards**: Role-Based Access Control, PBKDF2/SHA256 password hashing, Pseudonymous child tracking, 24/7 emergency hotline integrations.

---

## 🚀 How to Run the Applications

### 1. Launching the Web Application & Backend Server

#### Option A: One-Click Launch (Windows)
Double-click [`run_backend.bat`](file:///d:/MAD/madpbl/run_backend.bat) in the project root.

#### Option B: Terminal Command
```powershell
# Navigate to the backend folder
cd backend

# (Optional) Seed the database with realistic synthetic demo cases
python seed_data.py

# Start the Flask web server
python app.py
```
Open your browser and navigate to: **`http://localhost:5000`**

#### Pre-Configured Demo Accounts:
- **NGO Field Worker**: `worker@shelter.org` | Password: `Worker@123`
- **Child Counsellor**: `counsellor@care.org` | Password: `Counsellor@123`
- **System Administrator**: `admin@sheltercare.org` | Password: `Admin@123`

---

### 2. Launching the Flutter Mobile Application

The Flutter mobile interface in [`lib/main.dart`](file:///d:/MAD/madpbl/lib/main.dart) provides an on-the-go experience for field caseworkers:

```powershell
# Run on connected Android device, emulator, or Windows desktop
flutter run
```

---

## 🛡️ Ethical Safeguards & Crisis Numbers

This software implements strict juvenile mental health ethics:
- **Non-Diagnostic Disclaimer**: Screenings provide triage classification, **not** formal clinical diagnoses.
- **24/7 Emergency Helplines Integrated**:
  - **Childline India**: `1098` (Toll-Free Emergency Rescue)
  - **Tele-MANAS**: `14416` / `1800-891-4416` (National Tele-Mental Health)
  - **KIRAN**: `1800-599-0019` (Mental Health Rehabilitation)
