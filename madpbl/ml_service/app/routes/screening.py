from fastapi import APIRouter, HTTPException, Depends
from schemas.screening_schema import ScreeningInput, ScreeningPredictionResponse
from services.prediction import evaluate_psc_screening

router = APIRouter(prefix="/api/v1/screening", tags=["Mental Health Screening"])

@router.post("/predict", response_model=ScreeningPredictionResponse)
def predict_screening(input_data: ScreeningInput):
    """
    Evaluates validated caregiver questionnaire features and returns ML triage risk classification.
    """
    if not input_data.child_id or not input_data.responses:
        raise HTTPException(status_code=400, detail="child_id and responses mapping are required.")

    result = evaluate_psc_screening(
        child_id=input_data.child_id,
        age=input_data.age,
        responses=input_data.responses
    )
    return result
