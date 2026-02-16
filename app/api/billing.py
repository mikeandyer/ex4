"""Billing API Router."""

import logging
import uuid
from typing import Any, Optional

from fastapi import APIRouter, Depends, Header, Request
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from app.api.helpers import authenticate, error_response
from app.core.deps import get_db, get_stripe_port
from app.models.subscription import Subscription
from app.models.user import User
from app.models.website import Website

logger = logging.getLogger(__name__)

router = APIRouter()


@router.get("/prices", response_model=None)
def get_prices() -> dict[str, Any]:
    logger.info("Querying pricing plans")
    stripe = get_stripe_port()
    prices = stripe.get_prices()
    return {"success": True, "data": prices}


@router.post("/checkout-sessions", response_model=None)
async def create_checkout_session(
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    user_id, err = authenticate(authorization)
    if err:
        return err

    body = await request.json()
    price_id = body.get("price_id")

    if not price_id:
        return error_response(400, "VALIDATION_ERROR", "price_id is required")

    stripe = get_stripe_port()
    if not stripe.is_valid_price(price_id):
        return error_response(400, "VALIDATION_ERROR", "invalid price_id")

    user = db.query(User).filter_by(id=user_id).first()
    if not user:
        return error_response(404, "NOT_FOUND", "user not found")

    if not user.stripe_customer_id:
        customer_id = stripe.create_customer(user_id, user.email)
        user.stripe_customer_id = customer_id
        db.commit()
        logger.info("Stripe customer created: userId=%s, customerId=%s", user_id, customer_id)

    checkout_url = stripe.create_checkout_session(
        user.stripe_customer_id,
        price_id,
        metadata={"user_id": user_id, "website_id": body.get("website_id")},
    )

    logger.info("Checkout session created: userId=%s, priceId=%s", user_id, price_id)
    return {"success": True, "data": {"checkout_url": checkout_url}}


@router.post("/portal-sessions", response_model=None)
async def create_portal_session(
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    user_id, err = authenticate(authorization)
    if err:
        return err

    user = db.query(User).filter_by(id=user_id).first()
    if not user or not user.stripe_customer_id:
        return error_response(403, "FORBIDDEN", "no billing account found")

    stripe = get_stripe_port()
    body = await request.json()
    portal_url = stripe.create_portal_session(
        user.stripe_customer_id,
        return_url=body.get("return_url"),
    )

    logger.info("Portal session created: userId=%s", user_id)
    return {"success": True, "data": {"portal_url": portal_url}}


@router.get("/subscription", response_model=None)
def get_subscription(
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    user_id, err = authenticate(authorization)
    if err:
        return err

    subscription = db.query(Subscription).filter_by(user_id=user_id).first()
    if not subscription:
        return {"success": True, "data": None}

    return {
        "success": True,
        "data": {
            "subscription_id": subscription.stripe_subscription_id,
            "status": subscription.status,
            "price_id": subscription.stripe_price_id,
            "website_id": subscription.website_id,
            "cancel_at_period_end": str(subscription.cancel_at_period_end).lower(),
        },
    }


@router.get("/invoices", response_model=None)
def get_invoices(
    limit: Optional[int] = None,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    user_id, err = authenticate(authorization)
    if err:
        return err

    user = db.query(User).filter_by(id=user_id).first()
    if not user or not user.stripe_customer_id:
        return {"success": True, "data": []}

    stripe = get_stripe_port()
    invoices = stripe.get_customer_invoices(user.stripe_customer_id, limit=limit)

    return {"success": True, "data": invoices}


@router.get("/payment-methods", response_model=None)
def get_payment_methods(
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    user_id, err = authenticate(authorization)
    if err:
        return err

    user = db.query(User).filter_by(id=user_id).first()
    if not user or not user.stripe_customer_id:
        return {"success": True, "data": []}

    stripe = get_stripe_port()
    methods = stripe.get_customer_payment_methods(user.stripe_customer_id)

    result = []
    for m in methods:
        item = dict(m)
        if isinstance(item.get("is_default"), bool):
            item["is_default"] = str(item["is_default"]).lower()
        if isinstance(item.get("exp_month"), int):
            item["exp_month"] = str(item["exp_month"]).zfill(2)
        result.append(item)

    return {"success": True, "data": result}


@router.post("/webhook", response_model=None)
async def handle_webhook(
    request: Request,
    db: Session = Depends(get_db),
) -> dict[str, Any] | JSONResponse:
    stripe = get_stripe_port()

    signature = request.headers.get("stripe-signature", "")
    if not stripe.verify_webhook_signature(signature):
        logger.warning("Invalid webhook signature")
        return error_response(400, "INVALID_SIGNATURE", "invalid webhook signature")

    body = await request.json()
    event_type = body.get("type")
    data_object = body.get("data", {}).get("object", {})

    if event_type == "checkout.session.completed":
        _handle_checkout_completed(db, data_object)
    elif event_type == "customer.subscription.updated":
        _handle_subscription_updated(db, data_object)
    elif event_type == "customer.subscription.deleted":
        _handle_subscription_deleted(db, data_object)
    else:
        logger.info("Ignoring unsupported webhook event: type=%s", event_type)

    return {"success": True, "data": {"received": True}}


def _handle_checkout_completed(db: Session, data_object: dict) -> None:
    """處理 checkout.session.completed 事件。"""
    metadata = data_object.get("metadata", {})
    user_id = metadata.get("user_id")
    website_id = metadata.get("website_id")
    subscription_id = metadata.get("subscription_id")
    price_id = metadata.get("price_id")

    if website_id:
        existing_ws = db.query(Website).filter_by(id=website_id).first()
        if not existing_ws:
            ws = Website(
                id=website_id, user_id=user_id, name=website_id,
                subdomain=website_id, status="ACTIVE",
            )
            db.add(ws)
            db.flush()

    sub = Subscription(
        id=str(uuid.uuid4()),
        stripe_subscription_id=subscription_id,
        stripe_price_id=price_id,
        user_id=user_id,
        website_id=website_id,
        status="ACTIVE",
    )
    db.add(sub)

    if website_id:
        website = db.query(Website).filter_by(id=website_id).first()
        if website:
            website.subscription_status = "ACTIVE"

    user = db.query(User).filter_by(id=user_id).first()
    if user:
        user.plan = "PAID"

    db.commit()
    logger.info(
        "Checkout completed: userId=%s, subscriptionId=%s, websiteId=%s",
        user_id, subscription_id, website_id,
    )


def _handle_subscription_updated(db: Session, data_object: dict) -> None:
    """處理 customer.subscription.updated 事件。"""
    stripe_sub_id = data_object.get("id")
    new_status = data_object.get("status", "").upper()

    subscription = db.query(Subscription).filter_by(
        stripe_subscription_id=stripe_sub_id
    ).first()

    if not subscription:
        return

    subscription.status = new_status

    if subscription.website_id:
        website = db.query(Website).filter_by(id=subscription.website_id).first()
        if website:
            website.subscription_status = new_status

    db.commit()
    logger.info(
        "Subscription updated: subscriptionId=%s, status=%s",
        stripe_sub_id, new_status,
    )


def _handle_subscription_deleted(db: Session, data_object: dict) -> None:
    """處理 customer.subscription.deleted 事件。"""
    stripe_sub_id = data_object.get("id")

    subscription = db.query(Subscription).filter_by(
        stripe_subscription_id=stripe_sub_id
    ).first()

    if not subscription:
        return

    subscription.status = "CANCELED"

    if subscription.website_id:
        website = db.query(Website).filter_by(id=subscription.website_id).first()
        if website:
            website.subscription_status = "CANCELED"

    user_id = subscription.user_id
    active_subs = db.query(Subscription).filter(
        Subscription.user_id == user_id,
        Subscription.stripe_subscription_id != stripe_sub_id,
        Subscription.status.in_(["ACTIVE", "TRIALING"]),
    ).count()

    if active_subs == 0:
        user = db.query(User).filter_by(id=user_id).first()
        if user:
            user.plan = "FREE"

    db.commit()
    logger.info("Subscription deleted: subscriptionId=%s", stripe_sub_id)
