# specs/features/steps/aggregate_then/domain_linked_to_website_then.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 應綁定至網站 "{website_name}"')
def step_impl(context, domain, website_name):

    db_session = context.db_session
    db_session.expire_all()

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    expected_website_id = context.ids[website_name]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_domain(domain)

    assert domain_entity is not None, f"找不到網域 '{domain}'"
    assert domain_entity.website_id == expected_website_id, \
        f"網域 '{domain}' 的 website_id 預期為 '{expected_website_id}'，" \
        f"實際為 '{domain_entity.website_id}'"
