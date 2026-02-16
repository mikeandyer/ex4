# specs/features/steps/aggregate_then/domain_cloudflare_hostname_cleared.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 的 Cloudflare 主機名稱應被清除')
def step_impl(context, domain):

    db_session = context.db_session
    db_session.expire_all()

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_domain(domain)

    assert domain_entity is not None, f"找不到網域 '{domain}'"
    assert domain_entity.cloudflare_hostname_id is None, \
        f"網域 '{domain}' 的 cloudflare_hostname_id 預期為 None（已清除），" \
        f"實際為 '{domain_entity.cloudflare_hostname_id}'"
