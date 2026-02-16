from behave import then

from app.models.subscription import Subscription


@then('訂閱 "{subscription_id}" 狀態應為 "{status}"')
def step_impl(context, subscription_id, status):
    db_session = context.db_session
    db_session.expire_all()

    subscription = db_session.query(Subscription).filter_by(
        stripe_subscription_id=subscription_id
    ).first()
    assert subscription is not None, \
        f"找不到 stripe_subscription_id 為 '{subscription_id}' 的訂閱"
    assert subscription.status == status, \
        f"訂閱 '{subscription_id}' 狀態預期為 '{status}'，實際為 '{subscription.status}'"
