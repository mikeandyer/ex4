"""VerifyDNSAccess - System-Actor Domain Service（ConfigureDNS 子系統）。"""

from app.ports.http_health_check_port import HttpHealthCheckPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class VerifyDNSAccessService:
    """驗證完整的 DNS 解析 → Cloudflare Tunnel → Nginx 反向代理 → WordPress 容器鏈路。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        http_health_check_port: HttpHealthCheckPort,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.http_health_check_port = http_health_check_port

    def execute(self, website_id: str) -> None:
        """執行 DNS 存取驗證。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：RegisterSubdomainRoute 步驟必須已完成（proxy_config_path 存在）
        if not website.proxy_config_path:
            raise ValueError("網站尚未註冊子網域路由")

        # 3. 前置條件：Website 必須已有 wordpressUrl
        if not website.wordpress_url:
            raise ValueError("網站缺少 wordpressUrl")

        # 4. 前置條件：wordpressUrl 必須回應 HTTP 200
        status_code = self.http_health_check_port.check_status(website.wordpress_url)
        if status_code != 200:
            raise ValueError(
                f"wordpressUrl 回應狀態碼 {status_code}，預期 200"
            )

        # 5. 前置條件：wordpressUrl 回應內容必須包含 WordPress 特徵標記
        if not self.http_health_check_port.contains_wp_marker(website.wordpress_url):
            raise ValueError("wordpressUrl 回應不包含 WordPress 特徵標記")
