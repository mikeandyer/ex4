from behave import given

from app.models.website_log import WebsiteLog
from app.repositories.website_log_repository import WebsiteLogRepository


@given('event: deployment step {step:d} completed for website "{website_name}"')
def step_impl(context, step, website_name):
    db_session = context.db_session

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    # 寫入 deployment step 完成的 log
    log_repo = WebsiteLogRepository(db_session)
    log = WebsiteLog(
        website_id=website_id,
        type="DEPLOYMENT",
        step=step,
        status="COMPLETED",
        message=f"Deployment step {step} completed",
    )
    log_repo.save(log)
