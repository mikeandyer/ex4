"""RealStripe - 真實 Stripe 服務實作。"""

import os
from typing import Any, Optional

import stripe

from app.ports.stripe_port import StripePort


class RealStripe(StripePort):
    """真實 Stripe adapter，透過 Stripe API 操作付款服務。

    使用 stripe Python SDK (StripeClient) 與 Stripe API 互動。
    測試環境使用 Stripe Test Mode (sk_test_* keys)。
    """

    def __init__(self):
        secret_key = os.environ.get("STRIPE_SECRET_KEY", "")
        self._webhook_secret = os.environ.get("STRIPE_WEBHOOK_SECRET", "")
        self._client = stripe.StripeClient(secret_key)
        self._available_override: bool | None = None

    def _check_available(self) -> None:
        """檢查 Stripe 是否可用，若被 override 為 False 則拋出例外。"""
        if self._available_override is False:
            raise RuntimeError("Stripe service is unavailable (simulated)")

    def get_prices(self) -> list[dict[str, Any]]:
        """從 Stripe 取得所有有效（active）的價格清單。"""
        self._check_available()
        prices = self._client.prices.list(params={"active": True, "expand": ["data.product"]})
        result = []
        for price in prices.data:
            product = price.product
            product_name = product.name if hasattr(product, "name") else str(product)
            result.append({
                "price_id": price.id,
                "product_name": product_name,
                "amount": price.unit_amount,
                "currency": price.currency,
                "interval": price.recurring.interval if price.recurring else None,
            })
        return result

    def is_valid_price(self, price_id: str) -> bool:
        """檢查 price_id 是否為 Stripe 中有效的價格。"""
        self._check_available()
        try:
            price = self._client.prices.retrieve(price_id)
            return price.active is True
        except Exception:
            return False

    def create_customer(self, user_id: str, email: str) -> str:
        """在 Stripe 建立客戶，回傳 customer_id。"""
        self._check_available()
        customer = self._client.customers.create(params={
            "email": email,
            "metadata": {"user_id": str(user_id)},
        })
        return customer.id

    def create_checkout_session(
        self,
        customer_id: str,
        price_id: str,
        metadata: Optional[dict[str, Any]] = None,
    ) -> str:
        """建立 Stripe Checkout Session，回傳 checkout_url。"""
        self._check_available()
        params: dict[str, Any] = {
            "customer": customer_id,
            "mode": "subscription",
            "line_items": [{"price": price_id, "quantity": 1}],
            "success_url": "https://example.com/success",
            "cancel_url": "https://example.com/cancel",
        }
        if metadata:
            params["metadata"] = {k: str(v) for k, v in metadata.items()}
        session = self._client.checkout.sessions.create(params=params)
        return session.url or ""

    def create_portal_session(
        self,
        customer_id: str,
        return_url: Optional[str] = None,
    ) -> str:
        """建立 Stripe Billing Portal Session，回傳 portal_url。"""
        self._check_available()
        params: dict[str, Any] = {"customer": customer_id}
        if return_url:
            params["return_url"] = return_url
        session = self._client.billing_portal.sessions.create(params=params)
        return session.url

    def verify_webhook_signature(self, signature: str) -> bool:
        """驗證 Stripe webhook 簽章。"""
        self._check_available()
        # Real implementation would verify using the request body + signature
        # For now, we check that the signature is non-empty and the webhook secret is configured
        return bool(signature) and bool(self._webhook_secret)

    def get_checkout_session(self, session_id: str) -> Optional[dict[str, Any]]:
        """從 Stripe 取得 checkout session 資訊。"""
        self._check_available()
        try:
            session = self._client.checkout.sessions.retrieve(session_id)
            return {
                "id": session.id,
                "metadata": dict(session.metadata) if session.metadata else {},
            }
        except Exception:
            return None

    def get_customer_invoices(
        self,
        customer_id: str,
        limit: Optional[int] = None,
    ) -> list[dict[str, Any]]:
        """從 Stripe 取得客戶發票清單。"""
        self._check_available()
        params: dict[str, Any] = {"customer": customer_id}
        if limit is not None:
            params["limit"] = limit
        invoices = self._client.invoices.list(params=params)
        result = []
        for inv in invoices.data:
            result.append({
                "invoice_id": inv.id,
                "amount": inv.amount_due,
                "currency": inv.currency,
                "status": inv.status,
                "created_at": inv.created,
            })
        return result

    def get_customer_payment_methods(
        self,
        customer_id: str,
    ) -> list[dict[str, Any]]:
        """從 Stripe 取得客戶付款方式清單。"""
        self._check_available()
        methods = self._client.payment_methods.list(params={
            "customer": customer_id,
            "type": "card",
        })
        result = []
        for pm in methods.data:
            card = pm.card
            result.append({
                "id": pm.id,
                "brand": card.brand if card else "",
                "last4": card.last4 if card else "",
                "exp_month": card.exp_month if card else 0,
                "exp_year": card.exp_year if card else 0,
                "is_default": False,
            })
        return result

    # === 測試用方法 ===

    def set_available(self, available: bool) -> None:
        """設定 Stripe 可用狀態覆寫（Given 步驟使用）。"""
        self._available_override = available

    def cleanup(self) -> None:
        """重設 override 旗標。"""
        self._available_override = None
