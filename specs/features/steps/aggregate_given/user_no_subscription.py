from behave import given

from app.models.subscription import Subscription


@given('用戶 "{user_name}" 無有效訂閱')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    # 確保用戶無任何 subscription 記錄
    existing = db_session.query(Subscription).filter_by(user_id=user_id).all()
    for sub in existing:
        db_session.delete(sub)
    db_session.commit()
