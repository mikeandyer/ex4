"""WebsiteLog Repository - 使用 SQLAlchemy。"""

from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.website_log import WebsiteLog


class WebsiteLogRepository:
    """網站日誌 Repository。"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, log: WebsiteLog) -> None:
        """保存日誌到資料庫。"""
        self.session.merge(log)
        self.session.commit()

    def find_by_website_id(self, website_id: str) -> List[WebsiteLog]:
        """根據網站 ID 查詢所有日誌。"""
        return self.session.query(WebsiteLog).filter_by(
            website_id=website_id
        ).order_by(WebsiteLog.timestamp).all()

    def cancel_running_by_website_id(self, website_id: str) -> None:
        """取消指定網站的進行中日誌（status 已移至 deployment_logs）。"""
        pass

    def delete_by_website_id(self, website_id: str) -> None:
        """刪除指定網站的所有日誌。"""
        self.session.query(WebsiteLog).filter(
            WebsiteLog.website_id == website_id,
        ).delete()

    def find_filtered(
        self,
        website_id: str,
        log_type: Optional[str] = None,
        limit: int = 50,
        offset: int = 0,
    ) -> tuple[List[WebsiteLog], int]:
        """根據條件查詢日誌（含分頁）。回傳 (logs, total)。"""
        query = self.session.query(WebsiteLog).filter(
            WebsiteLog.website_id == website_id,
        )
        if log_type:
            query = query.filter(WebsiteLog.type == log_type.upper())

        total = query.count()
        logs = query.order_by(WebsiteLog.timestamp).offset(offset).limit(limit).all()
        return logs, total
