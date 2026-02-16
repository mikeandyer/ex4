from behave import then

from app.models.website_log import WebsiteLog
from app.repositories.website_repository import WebsiteRepository


@then('any in-progress deployment should be cancelled')
def step_impl(context):
    db_session = context.db_session

    # 重新整理 session 以取得最新資料
    db_session.expire_all()

    # 查詢所有 RUNNING 狀態的 deployment logs
    running_logs = db_session.query(WebsiteLog).filter(
        WebsiteLog.type == "DEPLOYMENT",
        WebsiteLog.status == "RUNNING",
    ).all()

    assert len(running_logs) == 0, \
        f"仍有 {len(running_logs)} 個進行中的部署未被取消"
