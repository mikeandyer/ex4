"""InstallWordPress - System-Actor Domain Service."""

from app.models.website_log import WebsiteLog
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class InstallWordPressService:
    """安裝 WordPress - 在基礎設施配置完成後，下載並安裝 WordPress。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        wordpress_port=None,
        infrastructure_port=None,
        event_collector=None,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.wordpress_port = wordpress_port
        self.infrastructure_port = infrastructure_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        """執行 WordPress 安裝"""
        # 1. 查詢 Website
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：狀態必須為 DEPLOYING
        if website.status != "DEPLOYING":
            raise ValueError(f"網站狀態必須為 DEPLOYING，目前為 {website.status}")

        # 3. 前置條件：ProvisionInfrastructure 步驟必須已完成
        logs = self.website_log_repo.find_by_website_id(website_id)
        provision_completed = any(
            log.step == "PROVISION_INFRASTRUCTURE" and log.status == "COMPLETED"
            for log in logs
        )
        if not provision_completed:
            raise ValueError("前一步驟 PROVISION_INFRASTRUCTURE 尚未完成")

        # 4. 前置條件：基礎設施資源必須處於就緒狀態
        infra_status = self.infrastructure_port.get_status(website_id)
        if infra_status == "unavailable":
            raise ValueError("基礎設施資源不可用")

        # 5. 呼叫外部服務安裝 WordPress
        self.wordpress_port.install(subdomain=website.subdomain)

        # 6. 更新網站狀態
        website.current_step = "INSTALL_WORDPRESS"
        website.progress_percentage = 50
        self.website_repo.save(website)

        # 7. 記錄部署日誌
        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step="INSTALL_WORDPRESS",
            status="COMPLETED",
            message="WordPress 安裝完成",
        )
        self.website_log_repo.save(log)
