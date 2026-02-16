"""FakeStripe - 測試用 Stripe 服務。"""

from typing import Any, Optional

from app.ports.stripe_port import StripePort


class FakeStripe(StripePort):
    """Stripe Fake 實作（測試用）。"""

    def __init__(self):
        self._prices = []
        self._checkout_sessions = {}
        self._customer_invoices = {}
        self._customer_payment_methods = {}

    # === 價格 ===

    def set_prices(self, prices):
        """設定有效價格清單（Given 步驟使用）。"""
        self._prices = prices

    def get_prices(self) -> list[dict[str, Any]]:
        """取得有效價格清單。"""
        return self._prices

    # === Checkout Sessions ===

    def set_checkout_session_metadata(self, session_id, metadata):
        """設定 checkout session 的 metadata（Given 步驟使用）。"""
        self._checkout_sessions[session_id] = metadata

    def get_checkout_session(self, session_id: str) -> Optional[dict[str, Any]]:
        """取得 checkout session 資訊。"""
        return self._checkout_sessions.get(session_id)

    # === 發票 ===

    def set_customer_invoices(self, customer_id, invoices):
        """設定客戶發票清單（Given 步驟使用）。"""
        self._customer_invoices[customer_id] = invoices

    def get_customer_invoices(
        self, customer_id: str, limit: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        """取得客戶發票清單。"""
        invoices = self._customer_invoices.get(customer_id, [])
        if limit is not None:
            return invoices[:limit]
        return invoices

    # === 付款方式 ===

    def set_customer_payment_methods(self, customer_id, payment_methods):
        """設定客戶付款方式清單（Given 步驟使用）。"""
        self._customer_payment_methods[customer_id] = payment_methods

    def get_customer_payment_methods(
        self, customer_id: str,
    ) -> list[dict[str, Any]]:
        """取得客戶付款方式清單。"""
        return self._customer_payment_methods.get(customer_id, [])

    # === API 方法（供 billing.py 呼叫）===

    def verify_webhook_signature(self, signature: str) -> bool:
        """驗證 Stripe webhook 簽章。"""
        return signature == "valid_test_signature"

    def is_valid_price(self, price_id: str) -> bool:
        """檢查 price_id 是否有效。"""
        if self._prices:
            return any(p["price_id"] == price_id for p in self._prices)
        return price_id.startswith("price_")

    def create_customer(self, user_id: str, email: str) -> str:
        """建立 Stripe 客戶，回傳 customer_id。"""
        return f"cus_{str(user_id)[:8]}"

    def create_checkout_session(
        self,
        customer_id: str,
        price_id: str,
        metadata: Optional[dict[str, Any]] = None,
    ) -> str:
        """建立結帳會話，回傳 checkout_url。"""
        return f"https://checkout.stripe.com/test/{price_id}"

    def create_portal_session(
        self,
        customer_id: str,
        return_url: Optional[str] = None,
    ) -> str:
        """建立帳務管理入口會話，回傳 portal_url。"""
        return f"https://billing.stripe.com/test/{customer_id}"
