"""Domain Model."""

import enum
from datetime import datetime
from typing import Optional

from sqlalchemy import DateTime, ForeignKey, Index, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.models import Base


class DomainStatus(str, enum.Enum):
    """網域狀態。"""

    PENDING_DNS = "PENDING_DNS"
    VERIFIED = "VERIFIED"
    LINKED = "LINKED"
    FAILED = "FAILED"


class Domain(Base):
    """獨立網域實體，用戶註冊的自訂網域，可綁定至網站。"""

    __tablename__ = "domains"

    id: Mapped[str] = mapped_column(String, primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String, ForeignKey("users.id"), nullable=False
    )
    domain: Mapped[str] = mapped_column(String, nullable=False, unique=True)
    status: Mapped[str] = mapped_column(
        String, nullable=False, default=DomainStatus.PENDING_DNS.value,
        server_default="PENDING_DNS"
    )
    verified_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    error: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    cloudflare_hostname_id: Mapped[Optional[str]] = mapped_column(
        String, nullable=True
    )
    website_id: Mapped[Optional[str]] = mapped_column(
        String, ForeignKey("websites.id"), nullable=True, unique=True
    )
    linked_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    cname_target: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    ingress_ip: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )
    deleted_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="domains")
    website: Mapped[Optional["Website"]] = relationship(
        "Website", back_populates="domain_link"
    )

    __table_args__ = (
        Index("ix_domains_user_id", "user_id"),
        Index("ix_domains_domain", "domain", unique=True),
        Index("ix_domains_website_id", "website_id", unique=True),
        Index("ix_domains_status", "status"),
    )
