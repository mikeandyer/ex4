# specs/features/steps/aggregate_then/deployment_progress.py

from behave import then

from app.models.website import Website


@then('網站 "{website_id}" 的 progressPercentage 應為 {expected_value:d}')
def step_impl(context, website_id, expected_value):
    """[事件風暴部位: Aggregate - Website]"""
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, \
        f"找不到網站 {website_id}"

    db_session.refresh(website)
    assert website.progress_percentage == expected_value, (
        f"預期 progressPercentage={expected_value}，"
        f"實際為 {website.progress_percentage}"
    )
