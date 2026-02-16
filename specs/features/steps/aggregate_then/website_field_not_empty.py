# specs/features/steps/aggregate_then/website_field_not_empty.py

from behave import then

from app.models.website import Website

# Feature File 欄位名稱 → ORM 欄位名稱映射
_FIELD_MAP = {
    "dbName": "db_name",
    "dbUser": "db_user",
    "dbPassword": "db_password",
    "containerId": "container_id",
    "containerPort": "container_port",
    "dnsRecordId": "dns_record_id",
    "proxyConfigPath": "proxy_config_path",
    "wordpressUrl": "wordpress_url",
    "wpAdminUrl": "wp_admin_url",
}


@then('網站 "{website_id}" 的 {field} 應為非空值')
def step_impl(context, website_id, field):

    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    db_session.refresh(website)

    orm_field = _FIELD_MAP.get(field, field)
    value = getattr(website, orm_field, None)
    assert value is not None and value != "", (
        f"預期網站 {website_id} 的 {field}（{orm_field}）為非空值，"
        f"實際為 {value!r}"
    )
