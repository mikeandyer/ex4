"""Subscription Model."""

import enum
from datetime import datetime
from typing import Optional

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.models import Base


class SubscriptionStatus(str, enum.Enum):
    """訂閱狀態。"""

    INCOMPLETE = "INCOMPLETE"
    TRIALING = "TRIALING"
    ACTIVE = "ACTIVE"
    PAST_DUE = "PAST_DUE"
    CANCELED = "CANCELED"
    UNPAID = "UNPAID"
    PAUSED = "PAUSED"


class Subscription(Base):
    """訂閱實體，記錄用戶針對特定網站的付費訂閱。"""

    __tablename__ = "subscriptions"

    id: Mapped[str] = mapped_column(String, primary_key=True)
    stripe_subscription_id: Mapped[str] = mapped_column(
        String, nullable=False, unique=True
    )
    stripe_price_id: Mapped[str] = mapped_column(String, nullable=False)
    user_id: Mapped[str] = mapped_column(
        String, ForeignKey("users.id"), nullable=False
    )
    website_id: Mapped[Optional[str]] = mapped_column(
        String, ForeignKey("websites.id"), nullable=True, unique=True
    )
    status: Mapped[str] = mapped_column(
        String, nullable=False, default=SubscriptionStatus.INCOMPLETE.value,
        server_default="INCOMPLETE"
    )
    current_period_start: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    current_period_end: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    cancel_at_period_end: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=False, server_default="false"
    )
    canceled_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="subscriptions")
    website: Mapped[Optional["Website"]] = relationship(
        "Website", back_populates="subscription"
    )

    __table_args__ = (
        Index("ix_subscriptions_stripe_subscription_id", "stripe_subscription_id", unique=True),
        Index("ix_subscriptions_user_id", "user_id"),
        Index("ix_subscriptions_website_id", "website_id", unique=True),
    )
