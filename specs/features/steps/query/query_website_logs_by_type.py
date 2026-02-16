from behave import when, use_step_matcher

use_step_matcher("re")


@when(r'user "(?P<user_name>[^"]+)" queries logs for website "(?P<website_name>[^"]+)" with type "(?P<log_type>[^"]+)"')
def step_impl(context, user_name, website_name, log_type):
    if user_name not in context.ids:
        raise KeyError(f"找不到用戶 '{user_name}' 的 ID")

    user_id = context.ids[user_name]
    token = context.jwt_helper.generate_token(user_id)

    if website_name not in context.ids:
        raise KeyError(f"找不到網站 '{website_name}' 的 ID")

    website_id = context.ids[website_name]

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs",
        headers={"Authorization": f"Bearer {token}"},
        params={"type": log_type},
    )
    context.last_response = response


use_step_matcher("parse")
