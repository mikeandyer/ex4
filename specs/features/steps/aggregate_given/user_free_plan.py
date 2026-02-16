from behave import given

from app.models.user import UserPlan
from app.repositories.user_repository import UserRepository


@given('user "{user_name}" is on free plan')
def step_impl(context, user_name):
    db_session = context.db_session

    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID，請先在 Given 步驟中建立用戶")

    user_id = context.ids[user_name]

    repository = UserRepository(db_session)
    user = repository.find_by_id(user_id)

    user.plan = UserPlan.FREE.value
    repository.save(user)
