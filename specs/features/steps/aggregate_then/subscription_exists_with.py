from behave import then

from app.models.subscription import Subscription


@then('訂閱應存在且包含：')
def step_impl(context):
    db_session = context.db_session
    db_session.expire_all()

    for row in context.table:
        stripe_sub_id = row.get("stripe_subscription_id")
        if stripe_sub_id:
            subscription = db_session.query(Subscription).filter_by(
                stripe_subscription_id=stripe_sub_id
            ).first()
            assert subscription is not None, \
                f"找不到 stripe_subscription_id 為 '{stripe_sub_id}' 的訂閱"

            if "status" in row.headings:
                assert subscription.status == row["status"], \
                    f"訂閱狀態預期為 '{row['status']}'，實際為 '{subscription.status}'"
            if "website_id" in row.headings and row["website_id"]:
                assert subscription.website_id == row["website_id"], \
                    f"訂閱 website_id 預期為 '{row['website_id']}'，實際為 '{subscription.website_id}'"
            if "stripe_price_id" in row.headings:
                assert subscription.stripe_price_id == row["stripe_price_id"], \
                    f"訂閱 stripe_price_id 預期為 '{row['stripe_price_id']}'，實際為 '{subscription.stripe_price_id}'"
