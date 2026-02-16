"""RegisterSubdomainRoute - System-Actor Domain Service（ConfigureDNS 子系統）。"""

from app.ports.nginx_port import NginxPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class RegisterSubdomainRouteService:
    """在共享 Nginx 反向代理中建立 server block 設定，將子網域路由至 WordPress 容器。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        nginx_port: NginxPort,
        base_domain: str = "mywebsitebuilder.com",
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.nginx_port = nginx_port
        self.base_domain = base_domain

    def execute(self, website_id: str) -> None:
        """執行子網域路由註冊。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：CreateDNSRecord 步驟必須已完成（dns_record_id 存在）
        if not website.dns_record_id:
            raise ValueError("網站尚未建立 DNS 記錄")

        # 3. 前置條件：共享 Nginx 反向代理必須處於運行中
        if not self.nginx_port.is_available():
            raise ValueError("共享 Nginx 反向代理不可連線")

        # 4. 前置條件：Website 必須已有 containerPort
        if not website.container_port:
            raise ValueError("網站缺少 containerPort")

        # 5. 前置條件：subdomain 尚未存在於 Nginx 設定中
        if self.nginx_port.route_exists(website.subdomain):
            raise ValueError(f"subdomain {website.subdomain} 的路由設定已存在")

        # 6. 建立 Nginx server block 路由
        proxy_config_path = self.nginx_port.create_route(
            website.subdomain, website.container_port, self.base_domain
        )

        # 7. 將 proxyConfigPath、wordpressUrl、wpAdminUrl 寫回 Website
        website.proxy_config_path = proxy_config_path
        website.wordpress_url = f"https://{website.subdomain}.{self.base_domain}"
        website.wp_admin_url = (
            f"https://{website.subdomain}.{self.base_domain}/wp-admin"
        )
        self.website_repo.save(website)
