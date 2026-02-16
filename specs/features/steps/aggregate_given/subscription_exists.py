import uuid

from behave import given

from app.models.subscription import Subscription
from app.models.user import User
from app.models.website import Website
from app.repositories.user_repository import UserRepository


@given('訂閱存在且包含：')
def step_impl(context):
    db_session = context.db_session

    for row in context.table:
        # 取得 user_id：優先使用 context 中已存在的用戶
        user_id = row.get("user_id")
        if not user_id or user_id == "":
            if context.ids:
                user_id = list(context.ids.values())[0]
            else:
                user_id = str(uuid.uuid4())
                user = User(id=user_id, name="DefaultUser", email="default@test.com")
                UserRepository(db_session).save(user)
                context.ids["DefaultUser"] = user_id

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
            stripe_price_id=row.get("stripe_price_id", "price_default"),
            user_id=user_id,
            website_id=website_id,
            status=row["status"],
        )
        db_session.add(subscription)

    db_session.commit()
