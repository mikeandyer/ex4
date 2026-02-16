# specs/features/steps/aggregate_given/database_info.py

from behave import given

from app.models.website import Website


@given('網站 "{website_id}" 的資料庫資訊為：')
def step_impl(context, website_id):
    """[事件風暴部位: Aggregate - Website]
    使用 SQLAlchemy 寫入 db_name, db_user, db_password 到 websites 表。
    """
    db_session = context.db_session

    website = (
        db_session.query(Website)
        .filter_by(id=website_id)
        .first()
    )
    assert website is not None, f"找不到網站 {website_id}"

    for row in context.table:
        website.db_name = row["dbName"]
        website.db_user = row["dbUser"]
        website.db_password = row["dbPassword"]

    db_session.commit()
