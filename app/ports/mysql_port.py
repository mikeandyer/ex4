"""MysqlPort - 共享 MySQL 服務介面。"""

from abc import ABC, abstractmethod


class MysqlPort(ABC):
    """共享 MySQL 容器服務介面。"""

    @abstractmethod
    def create_database(self, db_name: str, db_user: str, db_password: str) -> None:
        """在共享 MySQL 中建立資料庫與帳號。"""
        pass

    @abstractmethod
    def is_available(self) -> bool:
        """檢查共享 MySQL 容器是否可連線。"""
        pass
