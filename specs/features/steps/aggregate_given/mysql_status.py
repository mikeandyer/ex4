# specs/features/steps/aggregate_given/mysql_status.py

from behave import given


@given('共享 MySQL 狀態為 "{status}"')
def step_impl(context, status):
    """[事件風暴部位: External Service State - MySQL]"""
    if status == "unavailable":
        context.external.mysql.set_available(False)
    else:
        context.external.mysql.set_available(True)
