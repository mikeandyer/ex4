"""HandleDeploymentFailure - System-Actor Domain Service."""

from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class HandleDeploymentFailureService:
    def __init__(
        self,
        website_repo,
        website_log_repo,
        event_collector=None,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.event_collector = event_collector

    VALID_STEPS = {
        "PROVISION_INFRASTRUCTURE",
        "INSTALL_WORDPRESS",
        "CONFIGURE_WORDPRESS",
        "CONFIGURE_DNS",
    }

    def execute(self, website_id: str, failed_step: str, error_message: str) -> None:
        from app.models.website_log import WebsiteLog

        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        if website.status != "DEPLOYING":
            raise ValueError(f"網站狀態必須為 DEPLOYING，目前為 {website.status}")

        if failed_step not in self.VALID_STEPS:
            raise ValueError(f"無效的部署步驟名稱：{failed_step}")

        if not error_message:
            raise ValueError("錯誤訊息不可為空")

        # 更新網站狀態
        website.status = "FAILED"
        website.current_step = failed_step
        website.error_message = error_message
        self.website_repo.save(website)

        # 記錄失敗日誌
        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step=failed_step,
            status="FAILED",
            message=error_message,
        )
        self.website_log_repo.save(log)
