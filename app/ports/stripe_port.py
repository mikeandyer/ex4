"""StripePort - Stripe 服務介面。"""

from abc import ABC, abstractmethod
from typing import Any, Optional


class StripePort(ABC):
    """Stripe 服務介面。"""

    @abstractmethod
    def get_prices(self) -> list[dict[str, Any]]:
        """取得有效價格清單。"""
        pass

    @abstractmethod
    def is_valid_price(self, price_id: str) -> bool:
        """檢查 price_id 是否有效。"""
        pass

    @abstractmethod
    def create_customer(self, user_id: str, email: str) -> str:
        """建立 Stripe 客戶，回傳 customer_id。"""
        pass

    @abstractmethod
    def create_checkout_session(
        self,
        customer_id: str,
        price_id: str,
        metadata: Optional[dict[str, Any]] = None,
    ) -> str:
        """建立結帳會話，回傳 checkout_url。"""
        pass

    @abstractmethod
    def create_portal_session(
        self,
        customer_id: str,
        return_url: Optional[str] = None,
    ) -> str:
        """建立帳務管理入口會話，回傳 portal_url。"""
        pass

    @abstractmethod
    def verify_webhook_signature(self, signature: str) -> bool:
        """驗證 Stripe webhook 簽章。"""
        pass

    @abstractmethod
    def get_checkout_session(self, session_id: str) -> Optional[dict[str, Any]]:
        """取得 checkout session 資訊。"""
        pass

    @abstractmethod
    def get_customer_invoices(
        self,
        customer_id: str,
        limit: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        """取得客戶發票清單。"""
        pass

    @abstractmethod
    def get_customer_payment_methods(
        self,
        customer_id: str,
    ) -> list[dict[str, Any]]:
        """取得客戶付款方式清單。"""
        pass
