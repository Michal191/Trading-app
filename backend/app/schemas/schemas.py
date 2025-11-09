from pydantic import BaseModel
from datetime import datetime
from typing import Optional
from app.models.models import BrokerType, TradingStyle, TradeType, PositionType, ApprovalStatus


# Bot Account Schemas
class BotAccountBase(BaseModel):
    name: str
    broker: BrokerType
    trading_style: TradingStyle
    loss_limit_percentage: float
    account_balance: float
    initial_balance: float


class BotAccountCreate(BotAccountBase):
    pass


class BotAccountUpdate(BaseModel):
    name: Optional[str] = None
    trading_style: Optional[TradingStyle] = None
    loss_limit_percentage: Optional[float] = None
    account_balance: Optional[float] = None
    is_active: Optional[bool] = None


class BotAccount(BotAccountBase):
    id: str
    requires_approval: bool
    is_active: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# Trade Schemas
class TradeBase(BaseModel):
    bot_account_id: str
    symbol: str
    type: TradeType
    open_price: float
    close_price: float
    quantity: float
    open_time: datetime
    close_time: datetime
    profit_loss: float
    profit_loss_percentage: float


class TradeCreate(TradeBase):
    pass


class Trade(TradeBase):
    id: str

    class Config:
        from_attributes = True


# Position Schemas
class PositionBase(BaseModel):
    bot_account_id: str
    symbol: str
    type: PositionType
    entry_price: float
    current_price: float
    quantity: float
    open_time: datetime
    unrealized_profit_loss: float
    unrealized_profit_loss_percentage: float


class PositionCreate(PositionBase):
    pass


class PositionUpdate(BaseModel):
    current_price: float
    unrealized_profit_loss: float
    unrealized_profit_loss_percentage: float


class Position(PositionBase):
    id: str

    class Config:
        from_attributes = True


# Trade Approval Schemas
class TradeApprovalBase(BaseModel):
    bot_account_id: str
    symbol: str
    trade_type: str
    price: float
    quantity: float
    reason: Optional[str] = None


class TradeApprovalCreate(TradeApprovalBase):
    pass


class TradeApproval(TradeApprovalBase):
    id: str
    request_time: datetime
    status: ApprovalStatus

    class Config:
        from_attributes = True


# FCM Token Schema
class FCMTokenCreate(BaseModel):
    fcm_token: str


# Update Schemas
class TradingStyleUpdate(BaseModel):
    trading_style: TradingStyle


class LossLimitUpdate(BaseModel):
    loss_limit_percentage: float
