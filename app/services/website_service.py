"""Website Service - 網站業務邏輯。"""

import logging
import uuid

from app.exceptions import BusinessError, InvalidArgumentError
from app.models.user import UserPlan
from app.models.website import Website, WebsiteStatus
from app.repositories.user_repository import UserRepository
from app.repositories.website_log_repository import WebsiteLogRepository
from app.repositories.website_repository import WebsiteRepository

logger = logging.getLogger(__name__)

VALID_INDUSTRIES = {
    "Food & Beverage",
    "Technology",
    "Healthcare",
    "Education",
    "Retail",
    "Professional Services",
    "Real Estate",
    "Beauty & Wellness",
    "Travel & Hospitality",
    "Creative & Design",
    "Arts & Entertainment",
    "Finance & Insurance",
    "Construction",
    "Nonprofit",
    "Automotive",
    "Sports & Fitness",
    "Media & Publishing",
    "Other",
}


class WebsiteService:
    """網站業務邏輯服務。"""

    def __init__(
        self,
        user_repo: UserRepository,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository | None = None,
    ):
        self.user_repo = user_repo
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo

    def create_website(
        self,
        user_id: str,
        name: str | None,
        description: str | None = None,
        industry: str | None = None,
    ) -> Website:
        """建立網站。

        Raises:
            InvalidArgumentError: 參數驗證失敗
            BusinessError: 業務規則違反（如免費方案上限）
        """
        self._validate_name(name)
        self._validate_description(description)
        self._validate_industry(industry)
        self._check_free_plan_limit(user_id)
        assert name is not None  # validated above

        website_id = str(uuid.uuid4())
        subdomain = f"{name.lower().replace(' ', '-')}-{uuid.uuid4().hex[:6]}"

        website = Website(
            id=website_id,
            user_id=user_id,
            name=name,
            description=description,
            industry=industry,
            subdomain=subdomain,
            status=WebsiteStatus.PROVISIONING.value,
            current_step="Queued",
            progress_percentage=0,
        )

        self.website_repo.save(website)

        logger.info("Website created: websiteId=%s, userId=%s", website_id, user_id)

        result = self.website_repo.find_by_id(website_id)
        assert result is not None  # just saved above
        return result

    def permanently_delete(self, website: Website) -> None:
        """永久刪除網站及相關資源。"""
        assert self.website_log_repo is not None

        self.website_log_repo.cancel_running_by_website_id(website.id)
        self.website_log_repo.delete_by_website_id(website.id)
        self.website_repo.delete(website)

        logger.info("Website permanently deleted: websiteId=%s", website.id)

    def _validate_name(self, name: str | None) -> None:
        if not name:
            raise InvalidArgumentError("name is required")
        if len(name) > 100:
            raise InvalidArgumentError("name must not exceed 100 characters")

    def _validate_description(self, description: str | None) -> None:
        if description is None:
            return
        word_count = len(description.split())
        if word_count < 3:
            raise InvalidArgumentError("description must be at least 3 words")
        if word_count > 100:
            raise InvalidArgumentError("description must not exceed 100 words")

    def _validate_industry(self, industry: str | None) -> None:
        if industry is not None and industry not in VALID_INDUSTRIES:
            raise InvalidArgumentError("industry must be a valid IndustryType")

    def _check_free_plan_limit(self, user_id: str) -> None:
        user = self.user_repo.find_by_id(user_id)
        if user and user.plan == UserPlan.FREE.value:
            count = self.website_repo.count_by_user_id(user_id)
            if count >= 1:
                raise BusinessError(
                    "free plan allows only 1 website", status_code=403
                )
