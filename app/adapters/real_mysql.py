"""RealMySQL - 真實共享 MySQL 服務實作。"""

import pymysql

from app.ports.mysql_port import MysqlPort


class RealMySQL(MysqlPort):
    """真實 MySQL adapter，連接到實際的 MySQL 實例。"""

    def __init__(self, host: str, port: int, root_user: str, root_password: str):
        self._host = host
        self._port = port
        self._root_user = root_user
        self._root_password = root_password
        self._available_override: bool | None = None
        self._created_databases: list[dict] = []

    def create_database(self, db_name: str, db_user: str, db_password: str) -> None:
        """在真實 MySQL 中建立資料庫與帳號。"""
        conn = pymysql.connect(
            host=self._host,
            port=self._port,
            user=self._root_user,
            password=self._root_password,
        )
        try:
            with conn.cursor() as cursor:
                cursor.execute(f"CREATE DATABASE `{db_name}`")
                cursor.execute(
                    f"CREATE USER '{db_user}'@'%%' IDENTIFIED BY '{db_password}'"
                )
                cursor.execute(
                    f"GRANT ALL PRIVILEGES ON `{db_name}`.* TO '{db_user}'@'%%'"
                )
                cursor.execute("FLUSH PRIVILEGES")
            conn.commit()
        finally:
            conn.close()

        self._created_databases.append({"db_name": db_name, "db_user": db_user})

    def is_available(self) -> bool:
        """檢查 MySQL 是否可連線。尊重 _available_override（Given 步驟用）。"""
        if self._available_override is not None:
            return self._available_override
        try:
            conn = pymysql.connect(
                host=self._host,
                port=self._port,
                user=self._root_user,
                password=self._root_password,
                connect_timeout=3,
            )
            conn.close()
            return True
        except Exception:
            return False

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 MySQL 可用狀態覆寫（Given 步驟使用）。"""
        self._available_override = available

    def cleanup(self) -> None:
        """清理場景中建立的資料庫與帳號。"""
        if not self._created_databases:
            self._available_override = None
            return
        try:
            conn = pymysql.connect(
                host=self._host,
                port=self._port,
                user=self._root_user,
                password=self._root_password,
            )
            try:
                with conn.cursor() as cursor:
                    for entry in self._created_databases:
                        cursor.execute(
                            f"DROP DATABASE IF EXISTS `{entry['db_name']}`"
                        )
                        cursor.execute(
                            f"DROP USER IF EXISTS '{entry['db_user']}'@'%%'"
                        )
                    cursor.execute("FLUSH PRIVILEGES")
                conn.commit()
            finally:
                conn.close()
        except Exception:
            pass
        self._created_databases.clear()
        self._available_override = None
