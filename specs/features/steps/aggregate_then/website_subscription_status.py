from behave import then

from app.models.website import Website


@then('網站 "{website_id}" 的 subscription_status 應為 "{status}"')
def step_impl(context, website_id, status):
    db_session = context.db_session
    db_session.expire_all()

    website = db_session.query(Website).filter_by(id=website_id).first()
    assert website is not None, f"網站 '{website_id}' 不存在"
    assert website.subscription_status == status, \
        f"網站 '{website_id}' 的 subscription_status 預期為 '{status}'，" \
        f"實際為 '{website.subscription_status}'"
