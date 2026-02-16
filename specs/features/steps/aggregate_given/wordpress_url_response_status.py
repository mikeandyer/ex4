# specs/features/steps/aggregate_given/wordpress_url_response_status.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的 wordpressUrl 回應狀態為 {status_code:d}')
def step_impl(context, website_id, status_code):

    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"
    assert website.wordpress_url is not None, (
        f"網站 {website_id} 的 wordpressUrl 為空，無法設定回應狀態"
    )

    context.external.http_health_check.set_status_for_url(
        website.wordpress_url, status_code
    )
