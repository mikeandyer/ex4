# specs/features/steps/aggregate_then/domain_status_should_be.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 狀態應為 "{status}"')
def step_impl(context, domain, status):

    db_session = context.db_session
    db_session.expire_all()

    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    domain_id = context.ids[domain]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_id(domain_id)

    assert domain_entity is not None, f"找不到網域 '{domain}'"
    assert domain_entity.status == status, \
        f"網域 '{domain}' 預期狀態為 '{status}'，實際為 '{domain_entity.status}'"
