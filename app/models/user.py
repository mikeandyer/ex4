"""User Model."""

import enum
from datetime import datetime
from typing import Optional

from sqlalchemy import DateTime, Index, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.models import Base


class UserPlan(str, enum.Enum):
    """用戶方案。"""

    FREE = "FREE"
    PAID = "PAID"


class User(Base):
    """用戶實體。"""

    __tablename__ = "users"

    id: Mapped[str] = mapped_column(String, primary_key=True)
    name: Mapped[str] = mapped_column(String, nullable=False)
    email: Mapped[str] = mapped_column(String, nullable=False, unique=True)
    plan: Mapped[UserPlan] = mapped_column(
        String, nullable=False, default=UserPlan.FREE
    )
    stripe_customer_id: Mapped[Optional[str]] = mapped_column(
        String, nullable=True, unique=True
    )
    trial_sites_allowed: Mapped[int] = mapped_column(
        Integer, nullable=False, default=1, server_default="1"
    )
    trial_sites_used: Mapped[int] = mapped_column(
        Integer, nullable=False, default=0, server_default="0"
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )

    # Relationships
    websites: Mapped[list["Website"]] = relationship(
        "Website", back_populates="user"
    )
    subscriptions: Mapped[list["Subscription"]] = relationship(
        "Subscription", back_populates="user"
    )
    domains: Mapped[list["Domain"]] = relationship(
        "Domain", back_populates="user"
    )

    __table_args__ = (
        Index("ix_users_email", "email", unique=True),
        Index("ix_users_stripe_customer_id", "stripe_customer_id", unique=True),
    )
