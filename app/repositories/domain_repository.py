"""Domain Repository - 使用 SQLAlchemy。"""

from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.domain import Domain


class DomainRepository:
    """網域 Repository。"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, domain: Domain) -> None:
        """保存網域到資料庫。"""
        self.session.merge(domain)
        self.session.commit()

    def find_by_id(self, domain_id: str) -> Optional[Domain]:
        """根據 ID 查詢網域。"""
        return self.session.query(Domain).filter_by(id=domain_id).first()

    def find_by_domain(self, domain_name: str) -> Optional[Domain]:
        """根據網域名稱查詢。"""
        return self.session.query(Domain).filter_by(
            domain=domain_name
        ).first()

    def find_by_domain_and_user(self, domain_name: str, user_id: str) -> Optional[Domain]:
        """根據網域名稱和用戶 ID 查詢。"""
        return self.session.query(Domain).filter_by(
            domain=domain_name, user_id=user_id
        ).first()

    def find_all_by_user_id(self, user_id: str) -> List[Domain]:
        """查詢用戶擁有的所有網域（排除已軟刪除）。"""
        return self.session.query(Domain).filter_by(
            user_id=user_id
        ).filter(Domain.deleted_at.is_(None)).all()

    def count_verified_by_user_id(self, user_id: str) -> int:
        """計算用戶已驗證的網域數量。"""
        return self.session.query(Domain).filter_by(
            user_id=user_id, status="VERIFIED"
        ).filter(Domain.deleted_at.is_(None)).count()

    def find_by_website_id(self, website_id: str) -> Optional[Domain]:
        """根據網站 ID 查詢綁定的網域。"""
        return self.session.query(Domain).filter_by(
            website_id=website_id
        ).filter(Domain.deleted_at.is_(None)).first()
