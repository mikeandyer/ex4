from datetime import datetime
from typing import Optional

from deployment_log import DeploymentLog


class Deployment:

    def __init__(self, deployment_started_at: datetime) -> None:
        self._deployment_started_at = deployment_started_at
        self._deployment_completed_at: Optional[datetime] = None  # 0..1
        self._logs: list[DeploymentLog] = []  # 組合：1:*

    # ===== 業務方法 =====
    def start(self, website_id: str) -> None:
        if not website_id or not website_id.strip():
            raise ValueError("網站識別碼不可為空")
        self._deployment_started_at = datetime.now()

    def complete(self) -> None:
        self._deployment_completed_at = datetime.now()

    def add_log(self, log: DeploymentLog) -> None:
        self._logs.append(log)

    # ===== Getter =====
    @property
    def deployment_started_at(self) -> datetime:
        return self._deployment_started_at

    @property
    def deployment_completed_at(self) -> Optional[datetime]:
        return self._deployment_completed_at

    @property
    def logs(self) -> tuple[DeploymentLog, ...]:
        return tuple(self._logs)  # 集合保護：回傳不可變副本
