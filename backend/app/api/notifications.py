from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import uuid
from app.db.database import get_db
from app.models import models
from app.schemas import schemas

router = APIRouter()


@router.post("/register")
def register_fcm_token(
    token_data: schemas.FCMTokenCreate,
    db: Session = Depends(get_db)
):
    """Register or update FCM token for push notifications"""
    # Check if token already exists
    existing_token = db.query(models.FCMToken).filter(
        models.FCMToken.token == token_data.fcm_token
    ).first()

    if existing_token:
        return {"message": "Token already registered", "token_id": existing_token.id}

    # Create new token
    db_token = models.FCMToken(
        id=str(uuid.uuid4()),
        token=token_data.fcm_token
    )
    db.add(db_token)
    db.commit()
    db.refresh(db_token)

    return {"message": "Token registered successfully", "token_id": db_token.id}


@router.get("/tokens")
def get_all_fcm_tokens(db: Session = Depends(get_db)):
    """Get all registered FCM tokens (for admin/debugging)"""
    tokens = db.query(models.FCMToken).all()
    return {"tokens": [token.token for token in tokens]}
