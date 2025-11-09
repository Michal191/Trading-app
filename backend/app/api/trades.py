from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import uuid
from app.db.database import get_db
from app.models import models
from app.schemas import schemas

router = APIRouter()


@router.get("/bots/{bot_id}/trades/closed", response_model=List[schemas.Trade])
def get_closed_trades(bot_id: str, db: Session = Depends(get_db)):
    """Get all closed trades for a bot account"""
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    trades = db.query(models.Trade)\
        .filter(models.Trade.bot_account_id == bot_id)\
        .order_by(models.Trade.close_time.desc())\
        .all()

    return trades


@router.get("/trades/{trade_id}", response_model=schemas.Trade)
def get_trade(trade_id: str, db: Session = Depends(get_db)):
    """Get a specific trade"""
    trade = db.query(models.Trade).filter(models.Trade.id == trade_id).first()
    if not trade:
        raise HTTPException(status_code=404, detail="Trade not found")
    return trade


@router.post("/trades", response_model=schemas.Trade)
def create_trade(
    trade: schemas.TradeCreate,
    db: Session = Depends(get_db)
):
    """Create a new closed trade"""
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(
        models.BotAccount.id == trade.bot_account_id
    ).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    db_trade = models.Trade(
        id=str(uuid.uuid4()),
        **trade.model_dump()
    )
    db.add(db_trade)

    # Update bot account balance
    bot.account_balance += trade.profit_loss

    # Check if bot needs approval
    current_loss_percentage = ((bot.initial_balance - bot.account_balance) / bot.initial_balance) * 100
    bot.requires_approval = current_loss_percentage >= bot.loss_limit_percentage

    db.commit()
    db.refresh(db_trade)
    return db_trade
