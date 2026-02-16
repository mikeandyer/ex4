from datetime import datetime, timezone

from behave import given

from app.models.website_log import WebsiteLog
from app.repositories.website_log_repository import WebsiteLogRepository
from app.repositories.website_repository import WebsiteRepository


@given('event: deployment started for website "{website_name}"')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 更新 website status 為 DEPLOYING
    website_repo = WebsiteRepository(db_session)
    website = website_repo.find_by_id(website_id)
    website.status = "DEPLOYING"
    website.current_step = "Installing WordPress"
    website.progress_percentage = 50
    website.deployment_started_at = datetime.now(timezone.utc)
    website_repo.save(website)

    # 寫入 deployment 開始的 log
    log_repo = WebsiteLogRepository(db_session)
    log = WebsiteLog(
        website_id=website_id,
        type="DEPLOYMENT",
        status="RUNNING",
        message="Deployment started",
    )
    log_repo.save(log)
