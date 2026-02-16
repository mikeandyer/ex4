# specs/features/steps/aggregate_given/domain_nameservers_provider.py

from behave import given

from app.core.dns_state import set_provider


@given('網域 "{domain}" 的 nameservers 指向 "{provider}"')
def step_impl(context, domain, provider):
    # 儲存 nameserver provider 到 context.memo，供 Fake DNS Port 使用
    context.memo[f"{domain}_provider"] = provider
    # 同步到共享 DNS 狀態，供 API 端點使用
    set_provider(domain, provider)
