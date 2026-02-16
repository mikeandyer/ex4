# specs/features/steps/aggregate_given/dns_record_info.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的 DNS 記錄資訊為：')
def step_impl(context, website_id):
    """使用 SQLAlchemy 寫入 dns_record_id 到 websites 表。"""
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    for row in context.table:
        website.dns_record_id = row["dnsRecordId"]

    db_session.commit()
