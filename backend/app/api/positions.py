from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import uuid
from app.db.database import get_db
from app.models import models
from app.schemas import schemas

router = APIRouter()


@router.get("/bots/{bot_id}/positions/open", response_model=List[schemas.Position])
def get_open_positions(bot_id: str, db: Session = Depends(get_db)):
    """Get all open positions for a bot account"""
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    positions = db.query(models.Position)\
        .filter(models.Position.bot_account_id == bot_id)\
        .order_by(models.Position.open_time.desc())\
        .all()

    return positions


@router.get("/positions/{position_id}", response_model=schemas.Position)
def get_position(position_id: str, db: Session = Depends(get_db)):
    """Get a specific position"""
    position = db.query(models.Position).filter(models.Position.id == position_id).first()
    if not position:
        raise HTTPException(status_code=404, detail="Position not found")
    return position


@router.post("/positions", response_model=schemas.Position)
def create_position(
    position: schemas.PositionCreate,
    db: Session = Depends(get_db)
):
    """Create a new open position"""
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(
        models.BotAccount.id == position.bot_account_id
    ).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    db_position = models.Position(
        id=str(uuid.uuid4()),
        **position.model_dump()
    )
    db.add(db_position)
    db.commit()
    db.refresh(db_position)
    return db_position


@router.put("/positions/{position_id}", response_model=schemas.Position)
def update_position(
    position_id: str,
    position_update: schemas.PositionUpdate,
    db: Session = Depends(get_db)
):
    """Update a position (e.g., current price and unrealized P/L)"""
    db_position = db.query(models.Position).filter(
        models.Position.id == position_id
    ).first()
    if not db_position:
        raise HTTPException(status_code=404, detail="Position not found")

    update_data = position_update.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(db_position, key, value)

    db.commit()
    db.refresh(db_position)
    return db_position


@router.delete("/positions/{position_id}")
def close_position(position_id: str, db: Session = Depends(get_db)):
    """Close (delete) a position"""
    db_position = db.query(models.Position).filter(
        models.Position.id == position_id
    ).first()
    if not db_position:
        raise HTTPException(status_code=404, detail="Position not found")

    db.delete(db_position)
    db.commit()
    return {"message": "Position closed successfully"}
