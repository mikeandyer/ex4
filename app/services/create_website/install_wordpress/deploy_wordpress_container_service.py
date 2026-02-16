"""DeployWordPressContainer - System-Actor Domain Service（InstallWordPress 子系統）。"""

from app.ports.mysql_port import MysqlPort
from app.ports.docker_port import DockerPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class DeployWordPressContainerService:
    """拉取 WordPress Docker image 並啟動容器，連接到共享 MySQL。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        mysql_port: MysqlPort,
        docker_port: DockerPort,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.mysql_port = mysql_port
        self.docker_port = docker_port

    def execute(self, website_id: str) -> None:
        """執行 WordPress 容器部署。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：CreateDatabase 步驟必須已完成（Website 已有資料庫資訊）
        if website.db_name is None or website.db_user is None or website.db_password is None:
            raise ValueError(f"網站 {website_id} 尚未建立資料庫")

        # 3. 前置條件：共享 MySQL 必須可連線
        if not self.mysql_port.is_available():
            raise ValueError("共享 MySQL 不可連線")

        # 4. 前置條件：Docker Engine 必須運行中
        if not self.docker_port.is_available():
            raise ValueError("Docker Engine 未運行")

        # 5. 呼叫外部服務啟動 WordPress 容器
        result = self.docker_port.run_wordpress_container(
            db_host="localhost",
            db_name=website.db_name,
            db_user=website.db_user,
            db_password=website.db_password,
        )

        # 6. 將容器資訊寫回 Website
        website.container_id = result["container_id"]
        website.container_port = result["container_port"]
        self.website_repo.save(website)
