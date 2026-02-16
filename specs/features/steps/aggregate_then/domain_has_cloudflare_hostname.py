# specs/features/steps/aggregate_then/domain_has_cloudflare_hostname.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 應有 Cloudflare 主機名稱')
def step_impl(context, domain):

    db_session = context.db_session
    db_session.expire_all()

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_domain(domain)

    assert domain_entity is not None, f"找不到網域 '{domain}'"
    assert domain_entity.cloudflare_hostname_id is not None, \
        f"網域 '{domain}' 的 cloudflare_hostname_id 應為非空值，" \
        f"實際為 {domain_entity.cloudflare_hostname_id!r}"
