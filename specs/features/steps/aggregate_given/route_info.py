# specs/features/steps/aggregate_given/route_info.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的路由資訊為：')
def step_impl(context, website_id):
    """使用 SQLAlchemy 寫入 proxy_config_path, wordpress_url, wp_admin_url 到 websites 表。"""
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    for row in context.table:
        proxy_config_path = row["proxyConfigPath"]
        wordpress_url = row["wordpressUrl"]
        wp_admin_url = row["wpAdminUrl"]
        website.proxy_config_path = proxy_config_path if proxy_config_path else None
        website.wordpress_url = wordpress_url if wordpress_url else None
        website.wp_admin_url = wp_admin_url if wp_admin_url else None

    db_session.commit()
