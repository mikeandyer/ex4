# specs/features/steps/aggregate_given/domain_registered.py

import uuid

from behave import given

from app.models.domain import Domain, DomainStatus
from app.repositories.domain_repository import DomainRepository


@given('用戶 "{user_name}" 已註冊網域 "{domain}"')
def step_impl(context, user_name, domain):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    domain_id = str(uuid.uuid4())

    domain_entity = Domain(
        id=domain_id,
        user_id=user_id,
        domain=domain,
        status=DomainStatus.PENDING_DNS.value,
        cname_target=f"{domain}.cdn.cloudflare.net",
        ingress_ip="198.51.100.1",
    )

    repository = DomainRepository(db_session)
    repository.save(domain_entity)

    # 儲存 domain ID 到 context
    context.ids[domain] = domain_id
