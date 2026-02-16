from datetime import datetime
from typing import Optional

from deployment import Deployment


class Website:
    # 侷限：status 必須為 {PROVISIONING, DEPLOYING, ACTIVE, FAILED} 之一
    VALID_STATUSES = {"PROVISIONING", "DEPLOYING", "ACTIVE", "FAILED"}

    def __init__(self, name: str, subdomain: str, industry: str) -> None:
        self._set_status("PROVISIONING")
        self._name = name                                     # 無侷限
        self._subdomain = subdomain                           # 無侷限
        self._industry = industry                             # 無侷限
        self._current_step: Optional[str] = None              # 0..1
        self._set_progress_percentage(0)
        self._wordpress_url: Optional[str] = None             # 0..1
        self._wp_admin_url: Optional[str] = None              # 0..1
        self._wp_admin_user: Optional[str] = None             # 0..1
        self._wp_admin_password: Optional[str] = None         # 0..1
        self._error_message: Optional[str] = None             # 0..1
        self._deployment: Optional[Deployment] = None         # 組合 0..1

    # ===== 統一設置點 =====
    def _set_status(self, status: str) -> None:
        if status not in self.VALID_STATUSES:
            raise ValueError(f"狀態必須為 {self.VALID_STATUSES} 之一，收到: {status}")
        self._status = status

    def _set_progress_percentage(self, percentage: int) -> None:
        if percentage < 0 or percentage > 100:
            raise ValueError("進度百分比必須介於 0~100")
        self._progress_percentage = percentage

    # ===== 業務方法 =====
    def start_deployment(self) -> None:
        """PROVISIONING → DEPLOYING，建立 Deployment 組合"""
        if self._status != "PROVISIONING":
            raise ValueError("只有 PROVISIONING 狀態的網站可以開始部署")
        self._set_status("DEPLOYING")
        self._deployment = Deployment(datetime.now())

    def update_deployment_progress(self, current_step: str, progress_percentage: int) -> None:
        """更新部署進度（僅限 DEPLOYING 狀態）"""
        if self._status != "DEPLOYING":
            raise ValueError("只有 DEPLOYING 狀態的網站可以更新部署進度")
        self._current_step = current_step
        self._set_progress_percentage(progress_percentage)

    def complete_deployment(
        self,
        wordpress_url: str,
        wp_admin_url: str,
        wp_admin_user: str,
        wp_admin_password: str,
    ) -> None:
        """DEPLOYING → ACTIVE，記錄 WordPress 存取資訊"""
        if self._status != "DEPLOYING":
            raise ValueError("只有 DEPLOYING 狀態的網站可以完成部署")
        self._set_status("ACTIVE")
        self._set_progress_percentage(100)
        self._wordpress_url = wordpress_url
        self._wp_admin_url = wp_admin_url
        self._wp_admin_user = wp_admin_user
        self._wp_admin_password = wp_admin_password
        if self._deployment is not None:
            self._deployment.complete()

    def fail_deployment(self, error_message: str) -> None:
        """DEPLOYING → FAILED，記錄錯誤訊息"""
        if self._status != "DEPLOYING":
            raise ValueError("只有 DEPLOYING 狀態的網站可以標記部署失敗")
        self._set_status("FAILED")
        self._error_message = error_message

    def retry_deployment(self) -> None:
        """FAILED → DEPLOYING，清除錯誤、重設進度、重建 Deployment"""
        if self._status != "FAILED":
            raise ValueError("只有 FAILED 狀態的網站可以重試部署")
        self._set_status("DEPLOYING")
        self._error_message = None
        self._set_progress_percentage(0)
        self._deployment = Deployment(datetime.now())  # 組合：重建 Deployment

    # ===== Getter =====
    @property
    def status(self) -> str:
        return self._status

    @property
    def name(self) -> str:
        return self._name

    @property
    def subdomain(self) -> str:
        return self._subdomain

    @property
    def industry(self) -> str:
        return self._industry

    @property
    def current_step(self) -> Optional[str]:
        return self._current_step

    @property
    def progress_percentage(self) -> int:
        return self._progress_percentage

    @property
    def wordpress_url(self) -> Optional[str]:
        return self._wordpress_url

    @property
    def wp_admin_url(self) -> Optional[str]:
        return self._wp_admin_url

    @property
    def wp_admin_user(self) -> Optional[str]:
        return self._wp_admin_user

    @property
    def wp_admin_password(self) -> Optional[str]:
        return self._wp_admin_password

    @property
    def error_message(self) -> Optional[str]:
        return self._error_message

    @property
    def deployment(self) -> Optional[Deployment]:
        return self._deployment
