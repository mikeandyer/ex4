"""FakeMySQL - 測試用共享 MySQL 服務。"""


class FakeMySQL:
    """共享 MySQL Fake 實作（測試用）。"""

    def __init__(self):
        self._databases = {}
        self._available = True

    def create_database(self, db_name: str, db_user: str, db_password: str) -> None:
        """在 Fake MySQL 中建立資料庫。"""
        self._databases[db_name] = {
            "db_name": db_name,
            "db_user": db_user,
            "db_password": db_password,
        }

    def is_available(self) -> bool:
        """檢查 Fake MySQL 是否可連線。"""
        return self._available

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 MySQL 可用狀態（Given 步驟使用）。"""
        self._available = available
