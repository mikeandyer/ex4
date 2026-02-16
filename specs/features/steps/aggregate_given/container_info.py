# specs/features/steps/aggregate_given/container_info.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的容器資訊為：')
def step_impl(context, website_id):
    """[事件風暴部位: Aggregate - Website]
    使用 SQLAlchemy 寫入 container_id, container_port 到 websites 表。
    """
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    for row in context.table:
        website.container_id = row["containerId"]
        port_value = row["containerPort"]
        website.container_port = int(port_value) if port_value else None

    db_session.commit()
