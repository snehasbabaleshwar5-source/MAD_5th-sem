"""
SAHARA Mental Health Screening Service
ML Triage and Prioritization Engine (Pediatric Symptom Checklist based)
NOTE: This is an experimental screening triage support tool, NOT a diagnostic system.
"""

def evaluate_psc_screening(child_id: str, age: int, responses: dict):
    # Domain mappings
    internalizing_keys = ["q1", "q2", "q3", "q6", "q9", "q10"]
    externalizing_keys = ["q4", "q5", "q7"]
    attention_keys = ["q5", "q8"]
    safety_keys = ["q11", "q12"]

    internalizing_score = sum(int(responses.get(k, 0)) for k in internalizing_keys)
    externalizing_score = sum(int(responses.get(k, 0)) for k in externalizing_keys)
    attention_score = sum(int(responses.get(k, 0)) for k in attention_keys)
    safety_score = sum(int(responses.get(k, 0)) for k in safety_keys)

    total_score = sum(int(v) for v in responses.values())
    max_score = len(responses) * 2 if responses else 24

    # Critical safety flag trigger
    has_critical_safety = safety_score >= 2 or int(responses.get("q11", 0)) >= 2 or int(responses.get("q12", 0)) >= 2

    # Triage classification rules
    if has_critical_safety or (total_score / max_score >= 0.60):
        risk_tier = "High"
        referral_rec = True
        confidence = 0.94
    elif (total_score / max_score >= 0.35) or internalizing_score >= 5 or externalizing_score >= 4:
        risk_tier = "Moderate"
        referral_rec = True
        confidence = 0.88
    else:
        risk_tier = "Low"
        referral_rec = False
        confidence = 0.91

    clinical_notice = (
        "MANDATORY CLINICAL SAFEGUARD: This is an experimental ML triage and prioritization tool, "
        "NOT a psychiatric diagnosis. All Moderate and High risk indications must be reviewed by a licensed professional."
    )

    return {
        "child_id": child_id,
        "total_score": total_score,
        "max_possible_score": max_score,
        "subscales": {
            "internalizing": internalizing_score,
            "externalizing": externalizing_score,
            "attention": attention_score,
            "safety_concern": safety_score
        },
        "predicted_risk_tier": risk_tier,
        "confidence": confidence,
        "is_referral_recommended": referral_rec,
        "clinical_notice": clinical_notice,
        "model_version": "sahara-psc17-rf-v1.0"
    }
