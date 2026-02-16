# specs/features/steps/aggregate_given/wordpress_url_no_wp_marker.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的 wordpressUrl 回應不包含 WordPress 特徵標記')
def step_impl(context, website_id):

    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"
    assert website.wordpress_url is not None, (
        f"網站 {website_id} 的 wordpressUrl 為空，無法設定回應標記"
    )

    context.external.http_health_check.set_wp_marker_for_url(
        website.wordpress_url, False
    )
