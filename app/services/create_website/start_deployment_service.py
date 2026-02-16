"""StartDeployment - System-Actor Domain Service."""

from datetime import datetime, timezone

from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class StartDeploymentService:
    """啟動部署 - 在接收到 WebsiteCreated 事件後，將網站從 PROVISIONING 轉為 DEPLOYING。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo

    def execute(self, website_id: str) -> None:
        """執行啟動部署"""
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        if website.status != "PROVISIONING":
            raise ValueError(f"網站狀態必須為 PROVISIONING，目前為 {website.status}")

        website.status = "DEPLOYING"
        website.current_step = "START_DEPLOYMENT"
        website.deployment_started_at = datetime.now(timezone.utc)
        self.website_repo.save(website)
