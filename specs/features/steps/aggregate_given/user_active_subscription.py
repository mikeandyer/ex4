import uuid

from behave import given

from app.models.subscription import Subscription
from app.models.website import Website


@given('用戶 "{user_name}" 有有效訂閱：')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    for row in context.table:
        # 確保 website 存在（FK 約束）
        website_id = row.get("website_id")
        if website_id:
            existing_ws = db_session.query(Website).filter_by(id=website_id).first()
            if not existing_ws:
                ws = Website(
                    id=website_id, user_id=user_id, name=website_id,
                    subdomain=website_id, status="ACTIVE",
                )
                db_session.add(ws)
                db_session.flush()

        subscription = Subscription(
            id=str(uuid.uuid4()),
            stripe_subscription_id=row["stripe_subscription_id"],
            stripe_price_id=row.get("stripe_price_id", row.get("price_id", "price_default")),
            user_id=user_id,
            website_id=website_id,
            status=row["status"],
        )
        db_session.add(subscription)

    db_session.commit()
