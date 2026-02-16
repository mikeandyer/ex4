"""Global State Given Step: WordPress 容器健康檢查狀態設定。"""

from behave import given


@given('WordPress 容器健康檢查狀態為 "{status}"')
def step_impl(context, status):
    """覆寫 Docker 的 HTTP 健康檢查結果（全域覆寫，不依賴特定 port）。"""

    if status == "failing":
        context.external.docker.set_check_http_global_override(False)
