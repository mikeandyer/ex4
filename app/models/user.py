"""User Model."""

import enum
from datetime import datetime

from sqlalchemy import DateTime, Index, String, func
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
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )

    # Relationships
    websites: Mapped[list["Website"]] = relationship(
        "Website", back_populates="user"
    )

    __table_args__ = (Index("ix_users_email", "email", unique=True),)
