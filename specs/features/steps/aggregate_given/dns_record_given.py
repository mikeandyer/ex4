# specs/features/steps/aggregate_given/dns_record_given.py

from behave import given


@given('系統中已有以下 DNS 記錄：')
def step_impl(context):
    """[事件風暴部位: External Service State - DNS]
    設定 context.external.dns 的 Fake 已有記錄。
    """
    for row in context.table:
        subdomain = row["subdomain"]
        context.external.dns.add_existing_record(subdomain)
