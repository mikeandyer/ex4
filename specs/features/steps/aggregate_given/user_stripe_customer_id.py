import uuid

from behave import given

from app.models.user import User
from app.repositories.user_repository import UserRepository


@given('用戶 "{user_name}" 的 stripe_customer_id 為 "{customer_id}"')
def step_impl(context, user_name, customer_id):
    db_session = context.db_session

    # 如果用戶尚未建立，自動建立
    if user_name not in context.ids:
        user_id = str(uuid.uuid4())
        user = User(id=user_id, name=user_name, email=f"{user_name.lower()}@test.com")
        UserRepository(db_session).save(user)
        context.ids[user_name] = user_id

    user_id = context.ids[user_name]

    user = db_session.query(User).filter_by(id=user_id).first()
    assert user is not None, f"用戶 '{user_name}' 不存在"
    user.stripe_customer_id = customer_id
    db_session.commit()
