"""VerifyInstallation - System-Actor Domain Service（InstallWordPress 子系統）。"""

from app.ports.docker_port import DockerPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class VerifyInstallationService:
    """檢查 WordPress 容器是否正常運行，確認可透過分配的 port 存取。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        docker_port: DockerPort,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.docker_port = docker_port

    def execute(self, website_id: str) -> None:
        """執行安裝驗證。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：DeployWordPressContainer 步驟必須已完成
        if website.container_id is None:
            raise ValueError(f"網站 {website_id} 尚未部署容器")

        # 3. 前置條件：Website 必須已有 containerPort
        if website.container_port is None:
            raise ValueError(f"網站 {website_id} 缺少 containerPort")

        # 4. 前置條件（外部）：WordPress 容器必須正在運行中
        if not self.docker_port.is_container_running(website.container_id):
            raise ValueError(f"網站 {website_id} 的容器 {website.container_id} 未在運行中")

        # 5. 前置條件（外部）：容器 HTTP 健康檢查必須通過
        if not self.docker_port.check_http(website.container_port):
            raise ValueError(f"網站 {website_id} 的容器健康檢查失敗 (port {website.container_port})")

        # 6. 設定 wpStatus 為 running
        website.wp_status = "running"
        self.website_repo.save(website)
