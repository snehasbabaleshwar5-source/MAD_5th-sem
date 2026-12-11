"""
AI and NLP Module for Mental Health Screening and Supportive Interventions
Includes:
1. Clinically-informed age-appropriate questionnaires (Ages 6-9, 10-13, 14-17)
2. Scoring algorithms (Internalizing, Externalizing, Attention, Trauma/Safety)
3. Risk Classification Engine (Low, Moderate, High)
4. AI Summary Generator with Clinical Disclaimers
5. Child-Friendly AI Chatbot Response Generator with Empathetic NLP & Safety Triaging
"""
import re
from datetime import datetime

# ==============================================================================
# AGE-APPROPRIATE QUESTIONNAIRES DEFINITION
# ==============================================================================

QUESTIONNAIRES = {
    "6-9": {
        "title": "Child Wellbeing Check-in (Ages 6-9)",
        "description": "Simplified visual & emoji-supported questions assessing mood, fears, behavior, and feelings of safety.",
        "max_score": 24,
        "questions": [
            {
                "id": "q1",
                "text": "How often do you feel sad, down, or want to cry?",
                "subscale": "internalizing",
                "options": [
                    {"label": "Hardly ever / Never 😊", "score": 0},
                    {"label": "Sometimes 😐", "score": 1},
                    {"label": "A whole lot 😢", "score": 2}
                ]
            },
            {
                "id": "q2",
                "text": "Do you feel scared, nervous, or get tummy butterflies about things?",
                "subscale": "internalizing",
                "options": [
                    {"label": "Hardly ever 😊", "score": 0},
                    {"label": "Sometimes 😐", "score": 1},
                    {"label": "Almost every day 😰", "score": 2}
                ]
            },
            {
                "id": "q3",
                "text": "Is it hard for you to fall asleep, or do you have scary dreams?",
                "subscale": "internalizing",
                "options": [
                    {"label": "I sleep fine 😴", "score": 0},
                    {"label": "Sometimes 🌙", "score": 1},
                    {"label": "Very often / Nightmares 🌩️", "score": 2}
                ]
            },
            {
                "id": "q4",
                "text": "Do you feel super angry or feel like yelling, breaking toys, or stomping?",
                "subscale": "externalizing",
                "options": [
                    {"label": "Rarely / Never 🌿", "score": 0},
                    {"label": "Sometimes ⚡", "score": 1},
                    {"label": "A lot of times 💥", "score": 2}
                ]
            },
            {
                "id": "q5",
                "text": "Is it hard to sit still or keep your focus when listening to stories?",
                "subscale": "attention",
                "options": [
                    {"label": "Easy for me 🎯", "score": 0},
                    {"label": "A little tricky 🌀", "score": 1},
                    {"label": "Very hard to focus 🌪️", "score": 2}
                ]
            },
            {
                "id": "q6",
                "text": "Do you feel lonely or feel like nobody understands how you feel?",
                "subscale": "internalizing",
                "options": [
                    {"label": "I feel supported 💛", "score": 0},
                    {"label": "Sometimes 🌧️", "score": 1},
                    {"label": "Most of the time 💔", "score": 2}
                ]
            },
            {
                "id": "q7",
                "text": "Do you still enjoy playing games, drawing, or having fun?",
                "subscale": "positive_affect",
                "is_reverse": True,
                "options": [
                    {"label": "Yes! I love playing 🎨", "score": 0},
                    {"label": "A little bit 🧸", "score": 1},
                    {"label": "Not really / Never want to ☁️", "score": 2}
                ]
            },
            {
                "id": "q8",
                "text": "Do you feel safe and protected where you are staying right now?",
                "subscale": "safety",
                "is_critical": True,
                "options": [
                    {"label": "Yes, I feel safe 🛡️", "score": 0},
                    {"label": "Sometimes I'm unsure ⚠️", "score": 2},
                    {"label": "No, I feel unsafe 🚨", "score": 4}
                ]
            }
        ]
    },
    "10-13": {
        "title": "Youth Wellbeing & Resiliency Inventory (Ages 10-13)",
        "description": "Adapted from Pediatric Symptom Checklist (PSC-17) for pre-teens in shelter and transition environments.",
        "max_score": 30,
        "questions": [
            {
                "id": "q1",
                "text": "Feel sad, unhappy, or empty inside",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q2",
                "text": "Feel hopeless about tomorrow or the future",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q3",
                "text": "Worry excessively about things out of your control",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q4",
                "text": "Have trouble sleeping, frequent nightmares, or waking up exhausted",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q5",
                "text": "Lose temper quickly, get into verbal arguments or physical fights",
                "subscale": "externalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q6",
                "text": "Feel restless, agitated, or unable to sit still",
                "subscale": "attention",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q7",
                "text": "Difficulty concentrating or remembering daily tasks",
                "subscale": "attention",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q8",
                "text": "Isolate yourself from peers and shelter caregivers",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q9",
                "text": "Feel like you don't belong anywhere or that you're a burden",
                "subscale": "internalizing",
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Often (2)", "score": 2}]
            },
            {
                "id": "q10",
                "text": "Experience sudden flashbacks or bad memories of difficult events",
                "subscale": "trauma",
                "is_critical": True,
                "options": [{"label": "Never (0)", "score": 0}, {"label": "Sometimes (1)", "score": 1}, {"label": "Frequently (3)", "score": 3}]
            }
        ]
    },
    "14-17": {
        "title": "Adolescent Mental Health Screening (Ages 14-17)",
        "description": "Standardized screening adapted from PHQ-A & GAD-7 assessing depression, anxiety, stress, and self-harm vulnerability.",
        "max_score": 36,
        "questions": [
            {
                "id": "q1",
                "text": "Little interest or pleasure in doing activities you usually liked",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q2",
                "text": "Feeling down, depressed, irritable, or hopeless",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q3",
                "text": "Trouble falling or staying asleep, or sleeping way too much",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q4",
                "text": "Feeling tired, physically drained, or having very little energy",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q5",
                "text": "Feeling bad about yourself — that you are a failure or let yourself/family down",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q6",
                "text": "Feeling nervous, anxious, on edge, or unable to stop worrying",
                "subscale": "internalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q7",
                "text": "Becoming easily annoyed, frustrated, or irritable with peers and staff",
                "subscale": "externalizing",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q8",
                "text": "Unpleasant memories, images, or nightmares of traumatic past events",
                "subscale": "trauma",
                "options": [{"label": "Not at all (0)", "score": 0}, {"label": "Several days (1)", "score": 1}, {"label": "More than half the days (2)", "score": 2}, {"label": "Nearly every day (3)", "score": 3}]
            },
            {
                "id": "q9",
                "text": "Thoughts that you would be better off dead, or wanting to hurt yourself in some way",
                "subscale": "safety",
                "is_critical": True,
                "options": [
                    {"label": "Never (0)", "score": 0},
                    {"label": "A few times (Mild) (1)", "score": 1},
                    {"label": "Often (Moderate) (2)", "score": 2},
                    {"label": "Frequently / Active thoughts (Severe) (3)", "score": 3}
                ]
            }
        ]
    }
}


# ==============================================================================
# SCORING AND RISK CLASSIFICATION ENGINE
# ==============================================================================

def analyze_screening_responses(age_group, responses, open_notes=""):
    """
    Analyzes submitted questionnaire answers according to clinical scoring rules.
    Outputs:
    - total_score, max_score
    - domain scores: internalizing, externalizing, attention, trauma_safety
    - risk_level: 'Low', 'Moderate', 'High'
    - is_at_risk: bool
    - safety_flags: list of triggered emergency/safeguarding flags
    - ai_summary: generated clinical triage narrative
    - disclaimer: mandatory non-medical diagnosis disclaimer
    """
    questionnaire = QUESTIONNAIRES.get(age_group, QUESTIONNAIRES["10-13"])
    questions = questionnaire["questions"]
    max_score = questionnaire["max_score"]

    total_score = 0
    subscale_scores = {
        "internalizing": 0,
        "externalizing": 0,
        "attention": 0,
        "trauma": 0,
        "safety": 0,
        "positive_affect": 0
    }
    safety_flags = []

    for q in questions:
        qid = q["id"]
        chosen_score = int(responses.get(qid, 0))
        total_score += chosen_score
        subscale = q.get("subscale", "internalizing")
        subscale_scores[subscale] = subscale_scores.get(subscale, 0) + chosen_score

        # Check critical questions
        if q.get("is_critical"):
            if chosen_score >= 2:
                safety_flags.append(f"Critical flag triggered on {q['text'][:50]}... (Score: {chosen_score})")

    # NLP Analysis of open-ended caregiver/child notes
    nlp_sentiment, nlp_flags = analyze_text_sentiment(open_notes)
    if nlp_flags:
        safety_flags.extend(nlp_flags)

    # Determine Risk Classification
    # Thresholds calibrated per age group
    if age_group == "6-9":
        # Max score 24
        if len(safety_flags) > 0 or total_score >= 12 or subscale_scores.get("safety", 0) >= 2:
            risk_level = "High"
        elif total_score >= 6 or subscale_scores.get("internalizing", 0) >= 4 or subscale_scores.get("externalizing", 0) >= 3:
            risk_level = "Moderate"
        else:
            risk_level = "Low"

    elif age_group == "10-13":
        # Max score 30
        if len(safety_flags) > 0 or total_score >= 15 or subscale_scores.get("trauma", 0) >= 3:
            risk_level = "High"
        elif total_score >= 8 or subscale_scores.get("internalizing", 0) >= 6 or subscale_scores.get("externalizing", 0) >= 4:
            risk_level = "Moderate"
        else:
            risk_level = "Low"

    else: # "14-17"
        # Max score 36
        if len(safety_flags) > 0 or total_score >= 18 or subscale_scores.get("safety", 0) >= 1:
            risk_level = "High"
        elif total_score >= 9 or subscale_scores.get("internalizing", 0) >= 7:
            risk_level = "Moderate"
        else:
            risk_level = "Low"

    is_at_risk = (risk_level in ["Moderate", "High"])

    # Combine trauma and safety scores into trauma_safety_score
    trauma_safety_score = subscale_scores.get("trauma", 0) + subscale_scores.get("safety", 0)

    # Generate AI Clinical Summary
    ai_summary = generate_clinical_summary(
        age_group=age_group,
        risk_level=risk_level,
        total_score=total_score,
        max_score=max_score,
        subscales=subscale_scores,
        safety_flags=safety_flags,
        nlp_sentiment=nlp_sentiment
    )

    disclaimer = (
        "IMPORTANT ETHICAL & CLINICAL NOTICE: This assessment is an automated AI-assisted screening tool "
        "designed strictly for triage, risk identification, and supportive resource allocation in shelter environments. "
        "It does NOT constitute a formal psychiatric or psychological diagnosis. All Moderate and High risk indications "
        "must be reviewed promptly by a licensed counsellor or child welfare professional."
    )

    return {
        "total_score": total_score,
        "max_score": max_score,
        "internalizing_score": subscale_scores.get("internalizing", 0),
        "externalizing_score": subscale_scores.get("externalizing", 0),
        "attention_score": subscale_scores.get("attention", 0),
        "trauma_safety_score": trauma_safety_score,
        "risk_level": risk_level,
        "is_at_risk": 1 if is_at_risk else 0,
        "safety_flags": safety_flags,
        "ai_summary": ai_summary,
        "clinical_disclaimer": disclaimer,
        "subscales": subscale_scores
    }


def analyze_text_sentiment(text):
    """Simple keyword-based NLP sentiment and risk extractor for field observation notes."""
    if not text:
        return "neutral", []

    text_lower = text.lower()
    flags = []

    # High severity danger keywords
    critical_keywords = [
        "suicide", "kill myself", "end my life", "hurt myself", "cutting",
        "abuse", "beaten", "molested", "unsafe", "starving", "threatened"
    ]
    for kw in critical_keywords:
        if re.search(r"\b" + re.escape(kw) + r"\b", text_lower):
            flags.append(f"Observation note keyword alert: '{kw}' detected")

    negative_words = ["sad", "crying", "hopeless", "scared", "fear", "angry", "alone", "tired", "shaking", "withdrawn"]
    positive_words = ["happy", "smiling", "friendly", "cooperative", "safe", "calm", "hopeful", "playing", "better"]

    neg_count = sum(1 for w in negative_words if w in text_lower)
    pos_count = sum(1 for w in positive_words if w in text_lower)

    if neg_count > pos_count + 1:
        sentiment = "distressed"
    elif pos_count > neg_count:
        sentiment = "positive"
    else:
        sentiment = "neutral"

    return sentiment, flags


def generate_clinical_summary(age_group, risk_level, total_score, max_score, subscales, safety_flags, nlp_sentiment):
    """Generates an evidence-based narrative summary tailored to shelter case workers and counsellors."""
    pct = round((total_score / max_score) * 100) if max_score > 0 else 0
    lines = []

    lines.append(f"AI Clinical Screening Summary (Age Bracket: {age_group} Years):")
    lines.append(f"- Overall Distress Index: {total_score}/{max_score} ({pct}% of maximum score).")
    lines.append(f"- Assigned Triage Status: {risk_level.upper()} RISK.")

    # Breakdown narrative
    high_domains = []
    if subscales.get("internalizing", 0) >= 4:
        high_domains.append("Internalizing Symptoms (Sadness, Anxiety, Social Withdrawal)")
    if subscales.get("externalizing", 0) >= 3:
        high_domains.append("Externalizing Symptoms (Emotional Irritability, Behavioral Reactivity)")
    if subscales.get("attention", 0) >= 2:
        high_domains.append("Attention & Cognitive Regulation Difficulties")
    if subscales.get("trauma", 0) >= 2 or subscales.get("safety", 0) >= 1:
        high_domains.append("Trauma Exposure & Environmental Safety Concerns")

    if high_domains:
        lines.append("- Primary Stress Vectors Detected:")
        for dom in high_domains:
            lines.append(f"  • {dom}")
    else:
        lines.append("- No acute symptomatic domain elevations detected at this time.")

    # Safety Flags
    if safety_flags:
        lines.append("\n⚠️ URGENT SAFEGUARDING FLAGS:")
        for sf in safety_flags:
            lines.append(f"  ! {sf}")

    # Recommended Action Plan
    lines.append("\nRecommended Protocol:")
    if risk_level == "High":
        lines.append("1. Immediate Safeguarding Activation: Follow the shelter emergency protocol.")
        lines.append("2. Ensure child is supervised in a calming, secure physical environment.")
        lines.append("3. Immediate priority notification dispatched to the on-call licensed child counsellor.")
        lines.append("4. Connect with National Childline (1098) or Tele-MANAS (14416) if crisis intervention is required.")
    elif risk_level == "Moderate":
        lines.append("1. Referral to Counsellor: Schedule an individual supportive counselling session within 48–72 hours.")
        lines.append("2. Initiate structured group psycho-social activities at the shelter.")
        lines.append("3. Repeat formal screening in 14 to 21 days to assess symptom trajectory.")
    else: # Low Risk
        lines.append("1. Primary Support Pathway: Provide AI-assisted emotional wellness & coping tools.")
        lines.append("2. Encourage engaging in guided breathing, journaling, and positive play activities.")
        lines.append("3. Routine follow-up screening recommended in 30 days.")

    return "\n".join(lines)


# ==============================================================================
# AI EMOTIONAL SUPPORT CHATBOT (CHILD-FRIENDLY "MIMI THE COMPANION")
# ==============================================================================

MIMI_KNOWLEDGE_BASE = {
    "greetings": [
        "Hello friend! 🦉 I'm Mimi, your gentle helper bird. How are you feeling today?",
        "Hi there! 🌟 It's so nice to talk with you. What's on your mind right now?",
        "Welcome! 🎈 You are always safe here. How can I brighten your day?"
    ],
    "sadness": [
        "It's completely okay to feel sad or heavy sometimes, friend. Even the rain helps the flowers grow. 🌧️ Would you like to do a gentle breathing exercise with me, or talk about what happened?",
        "I hear you. Feeling sad can be really hard, especially when things around you feel uncertain. You are so brave just for being here. 💛 Want to draw or write in your Feelings Journal?"
    ],
    "fear_worry": [
        "When big worries show up, they can make our tummies feel shaky. 🌪️ Remember: you are safe right now with the shelter team. Let's try our 5-4-3-2-1 Grounding Game together!",
        "Take a slow breath with me... In... and Out... 🌬️ Worries are like clouds; they look big, but they always drift away. Would you like to try the Calm Breathing Bubble?"
    ],
    "anger": [
        "Anger is like a boiling teapot 🫖 — it means something hurt or felt unfair! It's okay to feel angry, but let's release that heat safely. How about stomping your feet 3 times or popping some worry bubbles?",
        "I understand. Feeling mad is normal. Let's take three giant lion breaths 🦁: breathe in deep, and blow all that fiery energy away!"
    ],
    "lonely": [
        "I'm right here with you! You are not alone, even if it feels quiet. The NGO workers and friends here care about you deeply. 🧸 Would you like to read an uplifting affirmation together?",
        "You matter so much in this big world. 🌟 Did you know you have special strengths? Tell me one thing you really like to do, like drawing or playing!"
    ],
    "coping_breathing": [
        "Let's do the 4-7-8 Calm Breathing! 🌬️ Inhale gently for 4 counts... Hold softly for 4... and breathe out like blowing a giant bubble for 6! Ready to start the interactive bubble?",
    ],
    "safety_crisis": [
        "Friend, I want to make sure you are completely safe. ❤️ You are very precious. Please let me connect you right now with your shelter caregiver or our friendly counsellor who is right nearby!",
    ]
}


def get_chatbot_response(user_message, child_nickname="friend"):
    """
    Child-friendly AI Chatbot dialogue manager.
    Produces validating, empathetic, trauma-informed supportive responses,
    suggests coping tools, and escalates if crisis language is detected.
    """
    msg = (user_message or "").strip().lower()

    # Safety check for crisis language in chat
    crisis_patterns = ["want to die", "kill myself", "cut myself", "hurt me", "somebody hit me", "unsafe", "touch me"]
    for p in crisis_patterns:
        if p in msg:
            return {
                "reply": (
                    f"Dear {child_nickname}, thank you for telling me. Your safety and feelings are the most important thing in the world. "
                    "I want to make sure you get help right now. I am alerting your trusted shelter worker and counsellor so they can support you gently."
                ),
                "suggested_action": "emergency_safeguarding",
                "escalate": True,
                "coping_tool": None
            }

    # Breathing trigger
    if any(w in msg for w in ["breath", "breathing", "calm down", "relax", "panic", "fast heart"]):
        return {
            "reply": f"That's a wonderful idea, {child_nickname}! Let's do some calm breathing together. Watching the breathing bubble expand and contract will help your body feel steady and relaxed. 🎈",
            "suggested_action": "open_breathing",
            "coping_tool": "breathing",
            "escalate": False
        }

    # Journal / Gratitude trigger
    if any(w in msg for w in ["journal", "write", "draw", "story", "gratitude"]):
        return {
            "reply": f"Writing or drawing is like opening a window to let fresh air into your heart! 🎨 Let's open your Feelings Journal where you can write down thoughts or pick your emotion stickers.",
            "suggested_action": "open_journal",
            "coping_tool": "journaling",
            "escalate": False
        }

    # Grounding 5-4-3-2-1 trigger
    if any(w in msg for w in ["grounding", "game", "sensory", "distract", "dizzy", "scared"]):
        return {
            "reply": f"Let's play the 5-4-3-2-1 Detective Game! 🕵️ First, look around the room and name 5 things you can see with your eyes right now. Tell me what you see!",
            "suggested_action": "open_grounding",
            "coping_tool": "grounding",
            "escalate": False
        }

    # Sad / crying
    if any(w in msg for w in ["sad", "cry", "crying", "unhappy", "tears", "miserable", "bad"]):
        return {
            "reply": f"I'm sending you a big, warm owl hug, {child_nickname}. 🦉💛 It is okay to cry. Tears wash away the dust from our eyes so we can see the stars again. Would you like to try the Calm Breathing Bubble, or hear a positive affirmation?",
            "suggested_action": "suggest_coping",
            "coping_tool": "affirmations",
            "escalate": False
        }

    # Anger / frustration
    if any(w in msg for w in ["angry", "mad", "hate", "fight", "punch", "scream", "furious"]):
        return {
            "reply": f"It sounds like you have a lot of fiery energy built up inside. That's totally okay to feel, but let's help your body cool down safely! 🌊 Let's try 3 slow, deep dragon breaths together. Blow all that heat away into the air!",
            "suggested_action": "open_breathing",
            "coping_tool": "breathing",
            "escalate": False
        }

    # Lonely / friend
    if any(w in msg for w in ["alone", "lonely", "no friends", "nobody loves", "miss my family", "miss home"]):
        return {
            "reply": f"I am right here with you, and the people at your shelter care about you so much. 🧸 You are worthy of love and kindness. Remember that you are never alone. Would you like to read our Daily Affirmation together?",
            "suggested_action": "open_affirmations",
            "coping_tool": "affirmations",
            "escalate": False
        }

    # Happy / positive
    if any(w in msg for w in ["happy", "good", "great", "better", "fun", "played", "smile"]):
        return {
            "reply": f"YAY! 🎉 Hearing that brings so much joy to my owl feathers! What was the best part of your day? Let's record this happy moment in your Feelings Journal so you can always remember it!",
            "suggested_action": "open_journal",
            "coping_tool": "journaling",
            "escalate": False
        }

    # General / Default response
    return {
        "reply": f"Thank you for sharing that with me, {child_nickname}! 🌟 Whatever you're going through, you are doing great. Would you like to try a calming breathing exercise, play the 5-4-3-2-1 grounding game, or write in your feelings journal?",
        "suggested_action": "show_coping_menu",
        "coping_tool": None,
        "escalate": False
    }
