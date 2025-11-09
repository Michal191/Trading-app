from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
import uuid
from app.db.database import get_db
from app.models import models
from app.schemas import schemas

router = APIRouter()


@router.get("/bots/{bot_id}/approvals/pending", response_model=List[schemas.TradeApproval])
def get_pending_approvals(bot_id: str, db: Session = Depends(get_db)):
    """Get all pending approval requests for a bot account"""
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(models.BotAccount.id == bot_id).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    approvals = db.query(models.TradeApproval)\
        .filter(
            models.TradeApproval.bot_account_id == bot_id,
            models.TradeApproval.status == models.ApprovalStatus.PENDING
        )\
        .order_by(models.TradeApproval.request_time.desc())\
        .all()

    return approvals


@router.get("/{approval_id}", response_model=schemas.TradeApproval)
def get_approval(approval_id: str, db: Session = Depends(get_db)):
    """Get a specific approval request"""
    approval = db.query(models.TradeApproval).filter(
        models.TradeApproval.id == approval_id
    ).first()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval not found")
    return approval


@router.post("", response_model=schemas.TradeApproval)
def create_approval_request(
    approval: schemas.TradeApprovalCreate,
    db: Session = Depends(get_db)
):
    """Create a new trade approval request

    This endpoint should be called by your trading bot when it needs approval
    to execute a trade due to reaching the loss limit.
    """
    # Verify bot exists
    bot = db.query(models.BotAccount).filter(
        models.BotAccount.id == approval.bot_account_id
    ).first()
    if not bot:
        raise HTTPException(status_code=404, detail="Bot account not found")

    # Create approval request
    db_approval = models.TradeApproval(
        id=str(uuid.uuid4()),
        **approval.model_dump()
    )
    db.add(db_approval)
    db.commit()
    db.refresh(db_approval)

    # TODO: Send push notification to mobile app
    # You can implement this using Firebase Cloud Messaging

    return db_approval


@router.post("/{approval_id}/approve")
def approve_trade(approval_id: str, db: Session = Depends(get_db)):
    """Approve a trade request"""
    approval = db.query(models.TradeApproval).filter(
        models.TradeApproval.id == approval_id
    ).first()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval not found")

    if approval.status != models.ApprovalStatus.PENDING:
        raise HTTPException(status_code=400, detail="Approval already processed")

    approval.status = models.ApprovalStatus.APPROVED
    db.commit()

    return {"message": "Trade approved", "approval_id": approval_id}


@router.post("/{approval_id}/reject")
def reject_trade(approval_id: str, db: Session = Depends(get_db)):
    """Reject a trade request"""
    approval = db.query(models.TradeApproval).filter(
        models.TradeApproval.id == approval_id
    ).first()
    if not approval:
        raise HTTPException(status_code=404, detail="Approval not found")

    if approval.status != models.ApprovalStatus.PENDING:
        raise HTTPException(status_code=400, detail="Approval already processed")

    approval.status = models.ApprovalStatus.REJECTED
    db.commit()

    return {"message": "Trade rejected", "approval_id": approval_id}
