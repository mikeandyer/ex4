import uuid

from behave import given

from app.models.user import User
from app.repositories.user_repository import UserRepository


@given('user "{user_name}" authenticates successfully')
def step_impl(context, user_name):
    db_session = context.db_session

    # 建立 User record
    user_id = str(uuid.uuid4())
    user = User(
        id=user_id,
        name=user_name,
        email=f"{user_name.lower()}@test.com",
    )

    repository = UserRepository(db_session)
    repository.save(user)

    # 儲存 ID 到 context
    context.ids[user_name] = user_id

    # 產生 JWT Token 並儲存
    token = context.jwt_helper.generate_token(user_id)
    context.memo[f"{user_name}_token"] = token
