# specs/features/steps/aggregate_given/domain_linked_to_website.py

from datetime import datetime, timezone

from behave import given

from app.models.domain import DomainStatus
from app.repositories.domain_repository import DomainRepository


@given('網域 "{domain}" 已綁定至網站 "{website_name}"')
def step_impl(context, domain, website_name):
    db_session = context.db_session

    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")
    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    domain_id = context.ids[domain]
    website_id = context.ids[website_name]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_id(domain_id)

    if domain_entity is None:
        raise ValueError(f"找不到網域 '{domain}' (ID: {domain_id})")

    domain_entity.status = DomainStatus.LINKED.value
    domain_entity.website_id = website_id
    domain_entity.linked_at = datetime.now(timezone.utc)
    repository.save(domain_entity)
