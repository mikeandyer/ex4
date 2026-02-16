# specs/features/steps/aggregate_given/user_verified_domains_count.py

import uuid
from datetime import datetime, timezone

from behave import given

from app.models.domain import Domain, DomainStatus
from app.repositories.domain_repository import DomainRepository


@given('用戶 "{user_name}" 已驗證 {count:d} 個網域')
def step_impl(context, user_name, count):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    repository = DomainRepository(db_session)

    for i in range(count):
        domain_id = str(uuid.uuid4())
        domain_entity = Domain(
            id=domain_id,
            user_id=user_id,
            domain=f"verified-{i + 1}-{uuid.uuid4().hex[:8]}.example.com",
            status=DomainStatus.VERIFIED.value,
            verified_at=datetime.now(timezone.utc),
            cloudflare_hostname_id=str(uuid.uuid4()),
            cname_target=f"verified-{i + 1}.cdn.cloudflare.net",
            ingress_ip="198.51.100.1",
        )
        repository.save(domain_entity)
