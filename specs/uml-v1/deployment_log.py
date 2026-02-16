from datetime import datetime


class DeploymentLog:
    # 侷限：status 必須為 {running, completed, failed} 之一
    VALID_STATUSES = {"running", "completed", "failed"}

    def __init__(self, step_name: str, status: str, message: str, timestamp: datetime) -> None:
        self._step_name = step_name
        self._set_status(status)
        self._message = message
        self._timestamp = timestamp

    # ===== 統一設置點 =====
    def _set_status(self, status: str) -> None:
        if status not in self.VALID_STATUSES:
            raise ValueError(f"狀態必須為 {self.VALID_STATUSES} 之一，收到: {status}")
        self._status = status

    # ===== 業務方法 =====
    def record(self, step_name: str, status: str, message: str) -> None:
        self._step_name = step_name
        self._set_status(status)
        self._message = message
        self._timestamp = datetime.now()

    # ===== Getter =====
    @property
    def step_name(self) -> str:
        return self._step_name

    @property
    def status(self) -> str:
        return self._status

    @property
    def message(self) -> str:
        return self._message

    @property
    def timestamp(self) -> datetime:
        return self._timestamp
