# specs/features/steps/aggregate_given/nginx_existing_routes.py

from behave import given


@given('共享 Nginx 中已有以下路由設定：')
def step_impl(context):

    for row in context.table:
        subdomain = row["subdomain"]
        context.external.nginx.add_existing_route(subdomain)
