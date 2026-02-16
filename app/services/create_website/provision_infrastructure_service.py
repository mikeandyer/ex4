"""ProvisionInfrastructure - System-Actor Domain Service."""

from app.models.website_log import WebsiteLog
from app.repositories.website_repository import WebsiteRepository
from app.repositories.website_log_repository import WebsiteLogRepository

SUPPORTED_INFRA_TYPES = {"kubernetes", "docker"}


class ProvisionInfrastructureService:
    """配置基礎設施 - 為 WordPress 網站配置基礎設施資源。"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        website_log_repo: WebsiteLogRepository,
        infrastructure_port=None,
        event_collector=None,
    ):
        self.website_repo = website_repo
        self.website_log_repo = website_log_repo
        self.infrastructure_port = infrastructure_port
        self.event_collector = event_collector

    def execute(self, website_id: str, cpu: int, memory: str, storage: str, infra_type: str) -> None:
        """執行基礎設施配置"""
        # 1. 查詢 Website
        website = self.website_repo.find_by_id(website_id)
        if website is None:
            raise ValueError(f"找不到網站 {website_id}")

        # 2. 前置條件：狀態必須為 DEPLOYING
        if website.status != "DEPLOYING":
            raise ValueError(f"網站狀態必須為 DEPLOYING，目前為 {website.status}")

        # 3. 前置條件：資源規格必須完整
        if cpu <= 0 or not memory or not storage:
            raise ValueError("資源規格不完整：CPU、記憶體、儲存空間皆為必填")

        # 4. 前置條件：基礎設施類型必須為系統支援的類型
        if infra_type not in SUPPORTED_INFRA_TYPES:
            raise ValueError(f"不支援的基礎設施類型：{infra_type}")

        # 5. 呼叫外部服務配置基礎設施
        self.infrastructure_port.provision(
            subdomain=website.subdomain,
            cpu=cpu,
            memory=memory,
            storage=storage,
            infra_type=infra_type,
        )

        # 6. 更新網站狀態
        website.current_step = "PROVISION_INFRASTRUCTURE"
        website.progress_percentage = 25
        self.website_repo.save(website)

        # 7. 記錄部署日誌
        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step="PROVISION_INFRASTRUCTURE",
            status="COMPLETED",
            message="基礎設施配置完成",
        )
        self.website_log_repo.save(log)
