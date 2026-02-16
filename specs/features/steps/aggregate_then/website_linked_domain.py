# specs/features/steps/aggregate_then/website_linked_domain.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網站 "{website_name}" 的綁定網域應為 "{domain}"')
def step_impl(context, website_name, domain):

    db_session = context.db_session
    db_session.expire_all()

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_website_id(website_id)

    assert domain_entity is not None, \
        f"網站 '{website_name}' 沒有綁定任何網域"
    assert domain_entity.domain == domain, \
        f"網站 '{website_name}' 綁定的網域預期為 '{domain}'，" \
        f"實際為 '{domain_entity.domain}'"
