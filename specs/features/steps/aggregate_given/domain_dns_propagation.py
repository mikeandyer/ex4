# specs/features/steps/aggregate_given/domain_dns_propagation.py

from behave import given

from app.core.dns_state import set_propagation


@given('網域 "{domain}" 的 DNS 傳播率為 A: {a_pct:d}%, CNAME: {cname_pct:d}%')
def step_impl(context, domain, a_pct, cname_pct):
    # 儲存傳播率到 context.memo，供 Fake DNS Port 使用
    context.memo[f"{domain}_a_propagation"] = a_pct
    context.memo[f"{domain}_cname_propagation"] = cname_pct
    # 同步到共享 DNS 狀態，供 API 端點使用
    set_propagation(domain, a_pct, cname_pct)
