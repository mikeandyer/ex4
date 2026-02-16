"""CreateDatabase - System-Actor Domain Service（InstallWordPress 子系統）。"""

import uuid

from app.ports.mysql_port import MysqlPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository


class CreateDatabaseService:
    """在共享 MySQL 容器中為網站建立專屬的 database 與帳號。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        mysql_port: MysqlPort,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.mysql_port = mysql_port

    def execute(self, website_id: str) -> None:
        """執行資料庫建立。"""
        # 1. 前置條件：websiteId 必須為有效的網站 ID
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：共享 MySQL 必須可連線
        if not self.mysql_port.is_available():
            raise ValueError("共享 MySQL 不可連線")

        # 3. 前置條件：該網站尚未有已建立的資料庫
        if website.db_name is not None:
            raise ValueError(f"網站 {website_id} 已有資料庫 {website.db_name}")

        # 4. 產生 UUID 作為 db 憑證
        db_name = f"wp_{uuid.uuid4().hex[:12]}"
        db_user = f"user_{uuid.uuid4().hex[:12]}"
        db_password = uuid.uuid4().hex

        # 5. 呼叫外部服務建立資料庫
        self.mysql_port.create_database(
            db_name=db_name,
            db_user=db_user,
            db_password=db_password,
        )

        # 6. 將資料庫資訊寫回 Website
        website.db_name = db_name
        website.db_user = db_user
        website.db_password = db_password
        self.website_repo.save(website)
