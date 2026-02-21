# Bridge-Query-Handler — Code Patterns (behave-python)

> 對應核心文件：`handlers/Bridge-Query-Handler.core.md`

## Pattern 1: 查詢部署日誌

```python
from behave import when


@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 產生 JWT Token
    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    # 呼叫既有 API
    response = context.api_client.get(
        f"/api/v1/websites/{website_id}/logs?type=deployment",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
```

## Pattern 2: 查詢網站詳細資料

```python
from behave import when


@when('查詢已建立的網站 "{website_name}" 的詳細資料')
def step_impl(context, website_name):
    """[事件風暴部位: Bridge Query - GetWebsiteDetail]"""

    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    user_id = context.ids.get("current_user", "USER-DEFAULT")
    token = context.jwt_helper.generate_token(user_id=user_id)

    response = context.api_client.get(
        f"/api/v1/websites/{website_id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    context.last_response = response
```

---

## Critical Rules 程式碼範例

### R1: 必須從 context.ids 查找 ID

```python
# 正確
website_id = context.ids.get(website_name)

# 錯誤
website_id = "WEB-001"
```

### R2: 使用 context.api_client 呼叫 API

```python
# 正確：透過 API
response = context.api_client.get(f"/api/v1/websites/{website_id}")
context.last_response = response

# 錯誤：直接查 DB
website = context.repos.website.find_by_id(website_id)
```

### R3: 儲存到 context.last_response

```python
# 正確
context.last_response = response

# 錯誤
context.last_result = response
```

### R4: 必須附帶 JWT Token

```python
# 正確：附帶 Token
user_id = context.ids.get("current_user", "USER-DEFAULT")
token = context.jwt_helper.generate_token(user_id=user_id)
response = context.api_client.get(url, headers={"Authorization": f"Bearer {token}"})
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator_query/              # Orchestrator Bridge Query Steps
    ├── __init__.py
    ├── query_deployment_logs.py     # 查詢部署日誌
    └── query_website_detail.py      # 查詢網站詳情
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
