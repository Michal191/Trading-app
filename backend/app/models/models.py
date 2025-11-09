from sqlalchemy import Column, String, Float, Boolean, DateTime, ForeignKey, Enum
from sqlalchemy.orm import relationship
from app.db.database import Base
from datetime import datetime
import enum


class BrokerType(str, enum.Enum):
    BINANCE = "binance"
    OANDA = "oanda"
    OTHER = "other"


class TradingStyle(str, enum.Enum):
    AGGRESSIVE = "aggressive"
    PASSIVE = "passive"


class TradeType(str, enum.Enum):
    BUY = "buy"
    SELL = "sell"


class PositionType(str, enum.Enum):
    LONG = "long"
    SHORT = "short"


class ApprovalStatus(str, enum.Enum):
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"


class BotAccount(Base):
    __tablename__ = "bot_accounts"

    id = Column(String, primary_key=True, index=True)
    name = Column(String, nullable=False)
    broker = Column(Enum(BrokerType), nullable=False)
    trading_style = Column(Enum(TradingStyle), default=TradingStyle.PASSIVE)
    loss_limit_percentage = Column(Float, default=5.0)
    requires_approval = Column(Boolean, default=False)
    account_balance = Column(Float, nullable=False)
    initial_balance = Column(Float, nullable=False)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    trades = relationship("Trade", back_populates="bot_account")
    positions = relationship("Position", back_populates="bot_account")
    approvals = relationship("TradeApproval", back_populates="bot_account")


class Trade(Base):
    __tablename__ = "trades"

    id = Column(String, primary_key=True, index=True)
    bot_account_id = Column(String, ForeignKey("bot_accounts.id"), nullable=False)
    symbol = Column(String, nullable=False)
    type = Column(Enum(TradeType), nullable=False)
    open_price = Column(Float, nullable=False)
    close_price = Column(Float, nullable=False)
    quantity = Column(Float, nullable=False)
    open_time = Column(DateTime, nullable=False)
    close_time = Column(DateTime, nullable=False)
    profit_loss = Column(Float, nullable=False)
    profit_loss_percentage = Column(Float, nullable=False)

    # Relationship
    bot_account = relationship("BotAccount", back_populates="trades")


class Position(Base):
    __tablename__ = "positions"

    id = Column(String, primary_key=True, index=True)
    bot_account_id = Column(String, ForeignKey("bot_accounts.id"), nullable=False)
    symbol = Column(String, nullable=False)
    type = Column(Enum(PositionType), nullable=False)
    entry_price = Column(Float, nullable=False)
    current_price = Column(Float, nullable=False)
    quantity = Column(Float, nullable=False)
    open_time = Column(DateTime, nullable=False)
    unrealized_profit_loss = Column(Float, default=0.0)
    unrealized_profit_loss_percentage = Column(Float, default=0.0)

    # Relationship
    bot_account = relationship("BotAccount", back_populates="positions")


class TradeApproval(Base):
    __tablename__ = "trade_approvals"

    id = Column(String, primary_key=True, index=True)
    bot_account_id = Column(String, ForeignKey("bot_accounts.id"), nullable=False)
    symbol = Column(String, nullable=False)
    trade_type = Column(String, nullable=False)
    price = Column(Float, nullable=False)
    quantity = Column(Float, nullable=False)
    request_time = Column(DateTime, default=datetime.utcnow)
    status = Column(Enum(ApprovalStatus), default=ApprovalStatus.PENDING)
    reason = Column(String, nullable=True)

    # Relationship
    bot_account = relationship("BotAccount", back_populates="approvals")


class FCMToken(Base):
    __tablename__ = "fcm_tokens"

    id = Column(String, primary_key=True, index=True)
    token = Column(String, unique=True, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
