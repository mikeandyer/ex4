"""Subscription Repository - 使用 SQLAlchemy。"""

from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.subscription import Subscription


class SubscriptionRepository:
    """訂閱 Repository。"""

    def __init__(self, session: Session):
        self.session = session

    def save(self, subscription: Subscription) -> None:
        """保存訂閱到資料庫。"""
        self.session.merge(subscription)
        self.session.commit()

    def find_by_id(self, subscription_id: str) -> Optional[Subscription]:
        """根據 ID 查詢訂閱。"""
        return self.session.query(Subscription).filter_by(id=subscription_id).first()

    def find_by_stripe_subscription_id(self, stripe_subscription_id: str) -> Optional[Subscription]:
        """根據 Stripe subscription ID 查詢訂閱。"""
        return self.session.query(Subscription).filter_by(
            stripe_subscription_id=stripe_subscription_id
        ).first()

    def find_by_user_id(self, user_id: str) -> List[Subscription]:
        """查詢用戶的所有訂閱。"""
        return self.session.query(Subscription).filter_by(user_id=user_id).all()

    def find_by_website_id(self, website_id: str) -> Optional[Subscription]:
        """根據網站 ID 查詢訂閱。"""
        return self.session.query(Subscription).filter_by(website_id=website_id).first()

    def delete(self, subscription: Subscription) -> None:
        """刪除訂閱。"""
        self.session.delete(subscription)
        self.session.commit()
