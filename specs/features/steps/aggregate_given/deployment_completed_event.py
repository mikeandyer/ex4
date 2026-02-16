from datetime import datetime, timezone

from behave import given

from app.models.website_log import WebsiteLog
from app.repositories.website_log_repository import WebsiteLogRepository
from app.repositories.website_repository import WebsiteRepository


@given('event: deployment completed for website "{website_name}"')
def step_impl(context, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 更新 website status 為 ACTIVE
    website_repo = WebsiteRepository(db_session)
    website = website_repo.find_by_id(website_id)
    website.status = "ACTIVE"
    website.progress_percentage = 100
    website.current_step = "Completed"
    website.wordpress_url = f"https://{website.subdomain}.website-builder.com"
    website.wp_admin_url = f"https://{website.subdomain}.website-builder.com/wp-admin"
    website.wp_admin_user = "admin"
    website.deployment_completed_at = datetime.now(timezone.utc)
    website_repo.save(website)

    # 寫入 deployment 完成的 log
    log_repo = WebsiteLogRepository(db_session)
    log = WebsiteLog(
        website_id=website_id,
        type="DEPLOYMENT",
        status="COMPLETED",
        message="Deployment completed successfully",
    )
    log_repo.save(log)
