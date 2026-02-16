# specs/features/steps/aggregate_then/domain_exists_for_user.py

from behave import then

from app.repositories.domain_repository import DomainRepository


@then('網域 "{domain}" 應存在於用戶 "{user_name}" 名下')
def step_impl(context, domain, user_name):

    db_session = context.db_session
    db_session.expire_all()

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]

    repository = DomainRepository(db_session)
    domain_entity = repository.find_by_domain(domain)

    assert domain_entity is not None, \
        f"找不到網域 '{domain}'"
    assert domain_entity.user_id == user_id, \
        f"網域 '{domain}' 的 user_id 預期為 '{user_id}'，實際為 '{domain_entity.user_id}'"
    assert domain_entity.deleted_at is None, \
        f"網域 '{domain}' 已被軟刪除（deleted_at={domain_entity.deleted_at}）"

    # 儲存 domain ID 到 context（供後續 Then 使用）
    context.ids[domain] = domain_entity.id
