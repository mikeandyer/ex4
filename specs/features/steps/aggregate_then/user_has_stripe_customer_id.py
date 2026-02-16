from behave import then

from app.models.user import User


@then('用戶 "{user_name}" 應有 stripe_customer_id')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]

    db_session.expire_all()
    user = db_session.query(User).filter_by(id=user_id).first()
    assert user is not None, f"用戶 '{user_name}' 不存在"
    assert user.stripe_customer_id is not None, \
        f"用戶 '{user_name}' 的 stripe_customer_id 應不為 None，實際為 None"
