from behave import given

from app.models.user import User


@given('用戶 "{user_name}" 無 Stripe 客戶記錄')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    # 確保用戶的 stripe_customer_id 為 None
    user = db_session.query(User).filter_by(id=user_id).first()
    assert user is not None, f"用戶 '{user_name}' 不存在"
    user.stripe_customer_id = None
    db_session.commit()
