"""Bridge Aggregate Then Step: 已建立的網站的指定欄位應為非空值。"""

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
}


@then('已建立的網站 "{website_name}" 的 {field_name} 應為非空值')
def step_impl(context, website_name, field_name):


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
    value = getattr(website, db_field, None)
    assert value is not None, (
        f"預期 {field_name}（{db_field}）為非空值，實際為 None"
    )
