"""CreateDNSRecord - System-Actor Domain Service（ConfigureDNS 子系統）。"""

from app.ports.dns_port import DNSPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class CreateDNSRecordService:
    """透過 Cloudflare API 建立 CNAME DNS 記錄，將子網域指向 Cloudflare Tunnel。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        dns_port: DNSPort,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.dns_port = dns_port

    def execute(self, website_id: str) -> None:
        """執行 DNS 記錄建立。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：Cloudflare API 必須可連線且認證有效
        if not self.dns_port.is_authenticated():
            raise ValueError("Cloudflare API 認證失敗")

        # 3. 前置條件：Cloudflare Tunnel 必須處於運行中
        if not self.dns_port.is_tunnel_available():
            raise ValueError("Cloudflare Tunnel 未運行")

        # 4. 前置條件：subdomain 不可為空
        if not website.subdomain:
            raise ValueError("網站缺少 subdomain")

        # 5. 前置條件：subdomain 在 DNS zone 中尚未存在同名記錄
        if self.dns_port.record_exists(website.subdomain):
            raise ValueError(f"subdomain {website.subdomain} 的 DNS 記錄已存在")

        # 6. 建立 DNS 記錄
        dns_record_id = self.dns_port.create_record(website.subdomain)

        # 7. 將 dns_record_id 寫回 Website
        website.dns_record_id = dns_record_id
        self.website_repo.save(website)
