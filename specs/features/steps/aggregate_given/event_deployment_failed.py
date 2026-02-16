from behave import given

from app.models.website_log import WebsiteLog
from app.repositories.website_log_repository import WebsiteLogRepository
from app.repositories.website_repository import WebsiteRepository


@given('event: deployment failed for website "{website_name}" with error "{error_message}"')
def step_impl(context, website_name, error_message):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 更新 website status 為 FAILED，設定 error_message
    website_repo = WebsiteRepository(db_session)
    website = website_repo.find_by_id(website_id)
    website.status = "FAILED"
    website.error_message = error_message
    website_repo.save(website)

    # 寫入 deployment 失敗的 log
    log_repo = WebsiteLogRepository(db_session)
    log = WebsiteLog(
        website_id=website_id,
        type="DEPLOYMENT",
        status="FAILED",
        message=f"Deployment failed: {error_message}",
    )
    log_repo.save(log)
