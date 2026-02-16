# specs/features/steps/aggregate_then/domain_not_linked.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 應未綁定任何網站')
def step_impl(context, domain):

    db_session = context.db_session
    db_session.expire_all()

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_domain(domain)

    assert domain_entity is not None, f"找不到網域 '{domain}'"
    assert domain_entity.website_id is None, \
        f"網域 '{domain}' 預期未綁定任何網站，" \
        f"但 website_id 為 '{domain_entity.website_id}'"
