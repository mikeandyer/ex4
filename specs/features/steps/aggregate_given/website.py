# specs/features/steps/aggregate_given/website.py

from behave import given

from app.models.user import User
from app.models.website import Website


@given('系統中有以下網站：')
def step_impl(context):
    """[事件風暴部位: Aggregate - Website]"""
    db_session = context.db_session

    # 確保預設用戶存在（滿足 FK 約束）
    default_user_id = "USER-DEFAULT"
    existing_user = db_session.query(User).filter_by(id=default_user_id).first()
    if not existing_user:
        db_session.add(User(
            id=default_user_id,
            name="Default User",
            email="default@test.com",
        ))
        db_session.flush()

    for row in context.table:
        user_id = row.get("userId", default_user_id)

        website = Website(
            id=row["websiteId"],
            user_id=user_id,
            name=row["name"],
            industry=row.get("industry"),
            status=row["status"],
            subdomain=row["subdomain"],
        )
        db_session.add(website)
        db_session.flush()

    db_session.commit()
