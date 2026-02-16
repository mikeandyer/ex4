# specs/features/steps/aggregate_given/deployment_log_given.py

from behave import given

from app.models.website_log import WebsiteLog


@given('網站 "{website_id}" 的部署日誌為：')
def step_impl(context, website_id):
    """[事件風暴部位: Aggregate - WebsiteLog]
    使用 SQLAlchemy 寫入真實 PostgreSQL，建立部署日誌前置資料。
    """
    db_session = context.db_session

    for row in context.table:
        log = WebsiteLog(
            website_id=website_id,
            type="DEPLOYMENT",
            step=row["step"].upper(),
            status=row["status"].upper(),
            message=f"{row['step']} {row['status']}",
        )
        db_session.add(log)
        db_session.flush()

    db_session.commit()
