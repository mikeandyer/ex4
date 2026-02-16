# specs/features/steps/aggregate_then/website_wp_status.py

from behave import then

from app.models.website import Website


@then('網站 "{website_id}" 的 wpStatus 應為 "{expected_value}"')
def step_impl(context, website_id, expected_value):
    """[事件風暴部位: Aggregate - Website]"""
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    db_session.refresh(website)
    assert website.wp_status == expected_value, (
        f"預期 wpStatus={expected_value}，"
        f"實際為 {website.wp_status!r}"
    )
