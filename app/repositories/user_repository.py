"""User Repository - 使用 SQLAlchemy。"""

from typing import Optional

from sqlalchemy.orm import Session

from app.models.user import User


class UserRepository:
    """用戶 Repository。"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, user: User) -> None:
        """保存用戶到資料庫。"""
        self.session.merge(user)
        self.session.commit()

    def find_by_id(self, user_id: str) -> Optional[User]:
        """根據 ID 查詢用戶。"""
        return self.session.query(User).filter_by(id=user_id).first()
