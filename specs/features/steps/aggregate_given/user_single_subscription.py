import uuid

from behave import given

from app.models.subscription import Subscription
from app.models.user import User
from app.models.website import Website
from app.repositories.user_repository import UserRepository


@given('用戶 "{user_name}" 僅有一個訂閱：')
def step_impl(context, user_name):
    db_session = context.db_session

    # 如果用戶尚未建立，自動建立
    if user_name not in context.ids:
        user_id = str(uuid.uuid4())
        user = User(id=user_id, name=user_name, email=f"{user_name.lower()}@test.com")
        UserRepository(db_session).save(user)
        context.ids[user_name] = user_id

    user_id = context.ids[user_name]

    # 先清除用戶所有訂閱
    existing = db_session.query(Subscription).filter_by(user_id=user_id).all()
    for sub in existing:
        db_session.delete(sub)
    db_session.flush()

    # 確保 website 存在（FK 約束）
    row = context.table[0]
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

    # 建立唯一一筆 subscription 記錄
    subscription = Subscription(
        id=str(uuid.uuid4()),
        stripe_subscription_id=row["stripe_subscription_id"],
        stripe_price_id=row.get("stripe_price_id", "price_default"),
        user_id=user_id,
        website_id=website_id,
        status=row["status"],
    )
    db_session.add(subscription)
    db_session.commit()
