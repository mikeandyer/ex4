"""ConfigureDNS - System-Actor Domain Service."""

from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class ConfigureDNSService:
    def __init__(
        self,
        website_repo,
        website_log_repo,
        dns_port=None,
        wordpress_port=None,
        event_collector=None,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.dns_port = dns_port
        self.wordpress_port = wordpress_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        from datetime import datetime, timezone
        from app.models.website_log import WebsiteLog

        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        if website.status != "DEPLOYING":
            raise ValueError(f"網站狀態必須為 DEPLOYING，目前為 {website.status}")

        # 檢查前一步驟 CONFIGURE_WORDPRESS 是否完成
        logs = self.website_log_repo.find_by_website_id(website_id)
        configure_wp_completed = any(
            log.step == "CONFIGURE_WORDPRESS" and log.status == "COMPLETED"
            for log in logs
        )
        if not configure_wp_completed:
            raise ValueError("前一步驟 CONFIGURE_WORDPRESS 尚未完成")

        # 檢查 subdomain 不為空
        if not website.subdomain:
            raise ValueError("網站缺少 subdomain")

        # 檢查 DNS 記錄是否已存在
        if self.dns_port.record_exists(website.subdomain):
            raise ValueError(f"subdomain {website.subdomain} 的 DNS 記錄已存在")

        # 建立 DNS 記錄
        self.dns_port.create_record(website.subdomain)

        # 設定 WordPress URL 與管理員資訊
        website.wordpress_url = f"https://{website.subdomain}.example.com"
        website.wp_admin_url = f"https://{website.subdomain}.example.com/wp-admin"
        website.wp_admin_user = "admin"
        website.wp_admin_password = "auto-generated-password"

        # 更新網站狀態為完成
        website.status = "ACTIVE"
        website.current_step = "CONFIGURE_DNS"
        website.progress_percentage = 100
        website.deployment_completed_at = datetime.now(timezone.utc)
        self.website_repo.save(website)

        # 記錄部署日誌
        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step="CONFIGURE_DNS",
            status="COMPLETED",
            message="DNS 設定完成",
        )
        self.website_log_repo.save(log)
