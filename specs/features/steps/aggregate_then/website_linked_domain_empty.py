# specs/features/steps/aggregate_then/website_linked_domain_empty.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網站 "{website_name}" 的綁定網域應為空')
def step_impl(context, website_name):

    db_session = context.db_session
    db_session.expire_all()

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_website_id(website_id)

    assert domain_entity is None, \
        f"網站 '{website_name}' 預期沒有綁定網域，" \
        f"但找到綁定的網域 '{domain_entity.domain}'"
