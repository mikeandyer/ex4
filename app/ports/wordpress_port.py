"""WordPressPort - WordPress 服務介面。"""

from abc import ABC, abstractmethod


class WordPressPort(ABC):
    """WordPress 服務介面。"""

    @abstractmethod
    def install(self, subdomain: str) -> dict:
        """安裝 WordPress 至指定的基礎設施。"""
        pass

    @abstractmethod
    def configure(self, subdomain: str, site_name: str, industry: str) -> dict:
        """設定 WordPress 管理員帳號、網站名稱、產業主題。"""
        pass

    @abstractmethod
    def get_status(self, subdomain: str) -> str:
        """查詢 WordPress 實例狀態。"""
        pass
