"""Website Model."""

import enum
from datetime import datetime
from typing import Optional

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, Integer, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.models import Base


class WebsiteStatus(str, enum.Enum):
    """網站狀態。"""

    PROVISIONING = "PROVISIONING"
    DEPLOYING = "DEPLOYING"
    ACTIVE = "ACTIVE"
    SUSPENDED = "SUSPENDED"
    FAILED = "FAILED"
    DELETED = "DELETED"


class IndustryType(str, enum.Enum):
    """產業類別。"""

    FOOD_BEVERAGE = "FOOD_BEVERAGE"
    TECHNOLOGY = "TECHNOLOGY"
    HEALTHCARE = "HEALTHCARE"
    EDUCATION = "EDUCATION"
    RETAIL = "RETAIL"
    PROFESSIONAL_SERVICES = "PROFESSIONAL_SERVICES"
    REAL_ESTATE = "REAL_ESTATE"
    BEAUTY_WELLNESS = "BEAUTY_WELLNESS"
    TRAVEL_HOSPITALITY = "TRAVEL_HOSPITALITY"
    CREATIVE_DESIGN = "CREATIVE_DESIGN"
    ARTS_ENTERTAINMENT = "ARTS_ENTERTAINMENT"
    FINANCE_INSURANCE = "FINANCE_INSURANCE"
    CONSTRUCTION = "CONSTRUCTION"
    NONPROFIT = "NONPROFIT"
    AUTOMOTIVE = "AUTOMOTIVE"
    SPORTS_FITNESS = "SPORTS_FITNESS"
    MEDIA_PUBLISHING = "MEDIA_PUBLISHING"
    OTHER = "OTHER"


class WebsiteSubStatus(str, enum.Enum):
    """網站訂閱狀態。"""

    NONE = "NONE"
    TRIAL = "TRIAL"
    TRIAL_EXPIRED = "TRIAL_EXPIRED"
    ACTIVE = "ACTIVE"
    PAST_DUE = "PAST_DUE"
    CANCELED = "CANCELED"


class Website(Base):
    """網站實體，代表用戶建立的 WordPress 網站。"""

    __tablename__ = "websites"

    id: Mapped[str] = mapped_column(String, primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String, ForeignKey("users.id"), nullable=False
    )
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(String(1000), nullable=True)
    industry: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    subdomain: Mapped[str] = mapped_column(String, nullable=False, unique=True)
    status: Mapped[str] = mapped_column(
        String, nullable=False, default=WebsiteStatus.PROVISIONING.value
    )
    wordpress_url: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    wp_admin_url: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    wp_admin_user: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    wp_admin_password: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    db_name: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    db_user: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    db_password: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    container_id: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    container_port: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    wp_status: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    dns_record_id: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    proxy_config_path: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    is_trial: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=False, server_default="false"
    )
    subscription_status: Mapped[str] = mapped_column(
        String, nullable=False, default=WebsiteSubStatus.NONE.value, server_default="NONE"
    )
    trial_started_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    trial_ends_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    linked_domain: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    current_step: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    progress_percentage: Mapped[int] = mapped_column(
        Integer, nullable=False, default=0, server_default="0"
    )
    error_message: Mapped[Optional[str]] = mapped_column(String, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now()
    )
    deployment_started_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )
    deployment_completed_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime, nullable=True
    )

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="websites")
    logs: Mapped[list["WebsiteLog"]] = relationship(
        "WebsiteLog", back_populates="website"
    )
    subscription: Mapped[Optional["Subscription"]] = relationship(
        "Subscription", back_populates="website", uselist=False
    )
    domain_link: Mapped[Optional["Domain"]] = relationship(
        "Domain", back_populates="website", uselist=False
    )

    __table_args__ = (
        Index("ix_websites_user_id", "user_id"),
        Index("ix_websites_subdomain", "subdomain", unique=True),
        Index("ix_websites_status", "status"),
    )
