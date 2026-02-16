"""WebsiteLog Model."""

import enum
from datetime import datetime
from typing import Optional

from sqlalchemy import DateTime, ForeignKey, Index, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.models import Base


class LogType(str, enum.Enum):
    """日誌類型。"""

    DEPLOYMENT = "DEPLOYMENT"
    RUNTIME = "RUNTIME"


class LogStatus(str, enum.Enum):
    """步驟狀態。"""

    RUNNING = "RUNNING"
    COMPLETED = "COMPLETED"
    FAILED = "FAILED"


class WebsiteLog(Base):
    """網站日誌實體，記錄部署和運行日誌。"""

    __tablename__ = "website_logs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    website_id: Mapped[str] = mapped_column(
        String, ForeignKey("websites.id"), nullable=False
    )
    type: Mapped[str] = mapped_column(String, nullable=False)
    step: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    status: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    message: Mapped[str] = mapped_column(String, nullable=False)
    timestamp: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )

    # Relationships
    website: Mapped["Website"] = relationship("Website", back_populates="logs")

    __table_args__ = (
        Index("ix_website_logs_website_id", "website_id"),
        Index("ix_website_logs_type", "type"),
        Index("ix_website_logs_step", "step"),
        Index("ix_website_logs_timestamp", "timestamp"),
    )
