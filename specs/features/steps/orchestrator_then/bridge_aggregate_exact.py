"""Bridge Aggregate Then Step: 已建立的網站的指定欄位應為指定值。"""

from behave import then

from app.models.website import Website


# camelCase → snake_case 映射表
_FIELD_MAP = {
    "dnsRecordId": "dns_record_id",
    "wordpressUrl": "wordpress_url",
    "wpAdminUrl": "wp_admin_url",
    "dbName": "db_name",
    "dbUser": "db_user",
    "containerId": "container_id",
    "containerPort": "container_port",
    "wpStatus": "wp_status",
    "proxyConfigPath": "proxy_config_path",
    "status": "status",
}


@then('已建立的網站 "{website_name}" 的 {field_name} 應為 "{expected_value}"')
def step_impl(context, website_name, field_name, expected_value):


    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    db_session = context.db_session
    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    db_session.refresh(website)

    # camelCase → snake_case
    db_field = _FIELD_MAP.get(field_name, field_name)
    actual_value = getattr(website, db_field, None)
    assert str(actual_value) == expected_value, (
        f"預期 {field_name}（{db_field}）= '{expected_value}'，"
        f"實際為 '{actual_value}'"
    )
