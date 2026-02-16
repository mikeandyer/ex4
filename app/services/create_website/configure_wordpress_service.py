"""ConfigureWordPress - System-Actor Domain Service."""

from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class ConfigureWordPressService:
    def __init__(
        self,
        website_repo,
        website_log_repo,
        wordpress_port=None,
        event_collector=None,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.wordpress_port = wordpress_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        if website.status != "DEPLOYING":
            raise ValueError(f"網站狀態必須為 DEPLOYING，目前為 {website.status}")

        # 檢查前一步驟 INSTALL_WORDPRESS 是否完成
        logs = self.website_log_repo.find_by_website_id(website_id)
        install_completed = any(
            log.step == "INSTALL_WORDPRESS" and log.status == "COMPLETED"
            for log in logs
        )
        if not install_completed:
            raise ValueError("前一步驟 INSTALL_WORDPRESS 尚未完成")

        # 檢查 WordPress 實例狀態
        wp_status = self.wordpress_port.get_status(website.subdomain)
        if wp_status != "running":
            raise ValueError(f"WordPress 未運行，目前狀態為 {wp_status}")

        # 檢查資料庫狀態
        db_status = self.wordpress_port.get_db_status(website.subdomain)
        if db_status != "available":
            raise ValueError(f"資料庫不可用，目前狀態為 {db_status}")

        # 檢查 name 和 industry
        if not website.name:
            raise ValueError("網站缺少 name")
        if not website.industry:
            raise ValueError("網站缺少 industry")

        # 呼叫 WordPress Port 設定
        self.wordpress_port.configure(
            subdomain=website.subdomain,
            site_name=website.name,
            industry=website.industry,
        )

        # 更新網站進度
        website.current_step = "CONFIGURE_WORDPRESS"
        website.progress_percentage = 75
        self.website_repo.save(website)

        # 記錄部署日誌
        from app.models.website_log import WebsiteLog

        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step="CONFIGURE_WORDPRESS",
            status="COMPLETED",
            message="WordPress 設定完成",
        )
        self.website_log_repo.save(log)
