from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import uuid
from app.db.database import get_db
from app.models import models
from app.schemas import schemas

router = APIRouter()


@router.get("", response_model=List[schemas.BotAccount])
def get_bot_accounts(db: Session = Depends(get_db)):
    """Get all bot accounts"""
    bots = db.query(models.BotAccount).all()
    return bots


@router.get("/{bot_id}", response_model=schemas.BotAccount)
def get_bot_account(bot_id: str, db: Session = Depends(get_db)):
    """Get a specific bot account"""
    bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")
    return bot


@router.post("", response_model=schemas.BotAccount)
def create_bot_account(
    bot: schemas.BotAccountCreate,
    db: Session = Depends(get_db)
):
    """Create a new bot account"""
    db_bot = models.BotAccount(
        id=str(uuid.uuid4()),
        **bot.model_dump()
    )
    db.add(db_bot)
    db.commit()
    db.refresh(db_bot)
    return db_bot


@router.put("/{bot_id}", response_model=schemas.BotAccount)
def update_bot_account(
    bot_id: str,
    bot_update: schemas.BotAccountUpdate,
    db: Session = Depends(get_db)
):
    """Update a bot account"""
    db_bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not db_bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    update_data = bot_update.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(db_bot, key, value)

    db.commit()
    db.refresh(db_bot)
    return db_bot


@router.put("/{bot_id}/trading-style", response_model=schemas.BotAccount)
def update_trading_style(
    bot_id: str,
    style_update: schemas.TradingStyleUpdate,
    db: Session = Depends(get_db)
):
    """Update bot trading style"""
    db_bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not db_bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    db_bot.trading_style = style_update.trading_style
    db.commit()
    db.refresh(db_bot)
    return db_bot


@router.put("/{bot_id}/loss-limit", response_model=schemas.BotAccount)
def update_loss_limit(
    bot_id: str,
    limit_update: schemas.LossLimitUpdate,
    db: Session = Depends(get_db)
):
    """Update bot loss limit percentage"""
    db_bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not db_bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    db_bot.loss_limit_percentage = limit_update.loss_limit_percentage

    # Check if bot should still require approval
    current_loss_percentage = ((db_bot.initial_balance - db_bot.account_balance) / db_bot.initial_balance) * 100
    db_bot.requires_approval = current_loss_percentage >= db_bot.loss_limit_percentage

    db.commit()
    db.refresh(db_bot)
    return db_bot


@router.delete("/{bot_id}")
def delete_bot_account(bot_id: str, db: Session = Depends(get_db)):
    """Delete a bot account"""
    db_bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not db_bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    db.delete(db_bot)
    db.commit()
    return {"message": "Bot account deleted successfully"}
