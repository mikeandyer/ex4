# specs/features/steps/aggregate_given/domain_deleted.py

from datetime import datetime, timezone

from behave import given

from app.repositories.domain_repository import DomainRepository


@given('用戶 "{user_name}" 已刪除網域 "{domain}"')
def step_impl(context, user_name, domain):
    db_session = context.db_session

    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    domain_id = context.ids[domain]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_id(domain_id)

    if domain_entity is None:
        raise ValueError(f"找不到網域 '{domain}' (ID: {domain_id})")

    domain_entity.deleted_at = datetime.now(timezone.utc)
    repository.save(domain_entity)
