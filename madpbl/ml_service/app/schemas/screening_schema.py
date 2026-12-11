from pydantic import BaseModel, Field
from typing import Dict, List, Optional

class ScreeningInput(BaseModel):
    child_id: str = Field(..., description="Pseudonymous Child ID (e.g. CHD-2026-0101)")
    age: int = Field(..., ge=1, le=18, description="Age of child")
    instrument_version: str = Field(default="PSC-17-Youth", description="Screening instrument")
    responses: Dict[str, int] = Field(..., description="Key-value mapping of item IDs to response scores (0, 1, 2)")
    notes: Optional[str] = Field(default="", description="Non-identifying behavioral field observation")

class SubscaleScores(BaseModel):
    internalizing: int
    externalizing: int
    attention: int
    safety_concern: int

class ScreeningPredictionResponse(BaseModel):
    child_id: str
    total_score: int
    max_possible_score: int
    subscales: SubscaleScores
    predicted_risk_tier: str # 'Low', 'Moderate', 'High'
    confidence: float
    is_referral_recommended: bool
    clinical_notice: str
    model_version: str
