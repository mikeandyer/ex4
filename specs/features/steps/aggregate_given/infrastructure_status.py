# specs/features/steps/aggregate_given/infrastructure_status.py

from behave import given


@given('網站 "{website_id}" 的基礎設施狀態為 "{status}"')
def step_impl(context, website_id, status):
    """[事件風暴部位: External Service State - Infrastructure]
    設定 context.external.infrastructure 的 Fake 狀態。
    """
    context.external.infrastructure.set_status(website_id, status)
