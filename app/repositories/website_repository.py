"""Website Repository - 使用 SQLAlchemy。"""

from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.website import Website


class WebsiteRepository:
    """網站 Repository。"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, website: Website) -> None:
        """保存網站到資料庫。"""
        self.session.merge(website)
        self.session.commit()

    def find_by_id(self, website_id: str) -> Optional[Website]:
        """根據 ID 查詢網站。"""
        return self.session.query(Website).filter_by(id=website_id).first()

    def find_by_name_and_user(self, name: str, user_id: str) -> Optional[Website]:
        """根據名稱和用戶 ID 查詢網站。"""
        return self.session.query(Website).filter_by(
            name=name, user_id=user_id
        ).first()

    def find_by_subdomain(self, subdomain: str) -> Optional[Website]:
        """根據子網域查詢網站。"""
        return self.session.query(Website).filter_by(subdomain=subdomain).first()

    def count_by_subdomain(self, subdomain: str) -> int:
        """計算特定子網域的數量（用於唯一性驗證）。"""
        return self.session.query(Website).filter_by(subdomain=subdomain).count()

    def count_by_user_id(self, user_id: str) -> int:
        """計算用戶擁有的網站數量。"""
        return self.session.query(Website).filter_by(user_id=user_id).count()

    def find_all_by_user_id(self, user_id: str) -> List[Website]:
        """查詢用戶擁有的所有網站。"""
        return self.session.query(Website).filter_by(user_id=user_id).all()

    def delete(self, website: Website) -> None:
        """刪除網站。"""
        self.session.delete(website)
        self.session.commit()
