# specs/features/steps/aggregate_given/domain_dns_verified.py

import uuid
from datetime import datetime, timezone

from behave import given

from app.models.domain import DomainStatus
from app.repositories.domain_repository import DomainRepository


@given('網域 "{domain}" 已通過 DNS 驗證')
def step_impl(context, domain):
    db_session = context.db_session

    if domain not in context.ids:
        raise KeyError(f"找不到網域 '{domain}' 的 ID")

    domain_id = context.ids[domain]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_id(domain_id)

    if domain_entity is None:
        raise ValueError(f"找不到網域 '{domain}' (ID: {domain_id})")

    domain_entity.status = DomainStatus.VERIFIED.value
    domain_entity.verified_at = datetime.now(timezone.utc)
    domain_entity.cloudflare_hostname_id = str(uuid.uuid4())
    repository.save(domain_entity)
