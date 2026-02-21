# Aggregate-Then-Handler Patterns (Python + Behave)

> 本檔案包含 System-Aggregate-Then-Handler 的框架特定程式碼範例。
> 核心方法論請參考：`handlers/System-Aggregate-Then-Handler.core.md`

---

## Import Patterns

```python
from behave import then
from app.repositories.website_repository import WebsiteRepository
from app.repositories.deployment_repository import DeploymentRepository
from app.repositories.deployment_log_repository import DeploymentLogRepository
```

---

## Pattern Examples

### Pattern 1: 驗證部署進度

```gherkin
And 網站 "WEB-001" 的 progressPercentage 應為 25
```

```python
from behave import then
from app.repositories.deployment_repository import DeploymentRepository


@then('網站 "{website_id}" 的 progressPercentage 應為 {progress:d}')
def step_impl(context, website_id, progress):
    db_session = context.db_session
    repository = DeploymentRepository(db_session)

    deployment = repository.find_by_website_id(website_id)
    assert deployment is not None, f"找不到網站 {website_id} 的部署記錄"
    assert deployment.progress_percentage == progress, \
        f"預期進度 {progress}%，實際 {deployment.progress_percentage}%"
```

### Pattern 2: 驗證網站狀態

```gherkin
And 網站 "WEB-001" 的 status 應為 "ACTIVE"
```

```python
from behave import then
from app.repositories.website_repository import WebsiteRepository


@then('網站 "{website_id}" 的 status 應為 "{expected_status}"')
def step_impl(context, website_id, expected_status):
    db_session = context.db_session
    repository = WebsiteRepository(db_session)

    website = repository.find_by_id(website_id)
    assert website is not None, f"找不到網站 {website_id}"
    assert website.status == expected_status, \
        f"預期狀態 {expected_status}，實際 {website.status}"
```

### Pattern 3: 驗證部署日誌（DataTable）

```gherkin
And 網站 "WEB-001" 的部署日誌應包含：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
```

```python
from behave import then
from app.repositories.deployment_log_repository import DeploymentLogRepository
from app.repositories.deployment_repository import DeploymentRepository


@then('網站 "{website_id}" 的部署日誌應包含：')
def step_impl(context, website_id):
    db_session = context.db_session
    deployment_repo = DeploymentRepository(db_session)
    log_repo = DeploymentLogRepository(db_session)

    deployment = deployment_repo.find_by_website_id(website_id)
    assert deployment is not None, f"找不到網站 {website_id} 的部署記錄"

    logs = log_repo.find_by_deployment_id(deployment.id)

    status_mapping = {
        "completed": "COMPLETED",
        "running": "RUNNING",
        "failed": "FAILED",
    }

    for row in context.table:
        expected_step = row['stepName']
        expected_status = status_mapping.get(row['status'], row['status'])

        matching_log = next(
            (l for l in logs if l.step_name == expected_step),
            None
        )
        assert matching_log is not None, \
            f"找不到步驟 {expected_step} 的部署日誌"
        assert matching_log.status == expected_status, \
            f"步驟 {expected_step} 預期狀態 {expected_status}，實際 {matching_log.status}"
```

### Pattern 4: 驗證欄位已設定（NOT NULL）

```gherkin
And 網站 "WEB-001" 的 WordPress 管理員資訊應已設定：
  | field           | set  |
  | wpAdminUser     | true |
  | wpAdminPassword | true |
```

```python
from behave import then
from app.repositories.website_repository import WebsiteRepository


@then('網站 "{website_id}" 的 WordPress 管理員資訊應已設定：')
def step_impl(context, website_id):
    db_session = context.db_session
    repository = WebsiteRepository(db_session)

    website = repository.find_by_id(website_id)
    assert website is not None, f"找不到網站 {website_id}"

    field_mapping = {
        "wpAdminUser": "wp_admin_user",
        "wpAdminPassword": "wp_admin_password",
    }

    for row in context.table:
        field_name = row['field']
        should_be_set = row['set'] == 'true'
        db_field = field_mapping.get(field_name, field_name)

        actual_value = getattr(website, db_field, None)
        if should_be_set:
            assert actual_value is not None, \
                f"欄位 {field_name} 預期已設定，但為 None"
        else:
            assert actual_value is None, \
                f"欄位 {field_name} 預期未設定，但為 {actual_value}"
```

### Pattern 5: 驗證 URL 資訊已設定

```gherkin
And 網站 "WEB-001" 的 URL 資訊應已設定：
  | field        | set  |
  | wordpressUrl | true |
  | wpAdminUrl   | true |
```

```python
from behave import then
from app.repositories.website_repository import WebsiteRepository


@then('網站 "{website_id}" 的 URL 資訊應已設定：')
def step_impl(context, website_id):
    db_session = context.db_session
    repository = WebsiteRepository(db_session)

    website = repository.find_by_id(website_id)
    assert website is not None, f"找不到網站 {website_id}"

    field_mapping = {
        "wordpressUrl": "wordpress_url",
        "wpAdminUrl": "wp_admin_url",
    }

    for row in context.table:
        field_name = row['field']
        should_be_set = row['set'] == 'true'
        db_field = field_mapping.get(field_name, field_name)

        actual_value = getattr(website, db_field, None)
        if should_be_set:
            assert actual_value is not None, \
                f"欄位 {field_name} 預期已設定，但為 None"
```

### Pattern 6: 驗證時間戳已設定

```gherkin
And 網站 "WEB-001" 的 deploymentCompletedAt 應已設定
```

```python
from behave import then
from app.repositories.deployment_repository import DeploymentRepository


@then('網站 "{website_id}" 的 deploymentCompletedAt 應已設定')
def step_impl(context, website_id):
    db_session = context.db_session
    repository = DeploymentRepository(db_session)

    deployment = repository.find_by_website_id(website_id)
    assert deployment is not None, f"找不到網站 {website_id} 的部署記錄"
    assert deployment.completed_at is not None, \
        f"部署完成時間預期已設定，但為 None"
```

---

## Query Strategy 範例

### 以 website_id 查詢部署

```python
deployment = repository.find_by_website_id(website_id="WEB-001")
```

### 鏈式查詢（先查父 Aggregate，再查子 Aggregate）

```python
deployment = deployment_repo.find_by_website_id(website_id)
logs = log_repo.find_by_deployment_id(deployment.id)
```

---

## Context 物件用法

| 物件 | 用途 | 範例 |
|---|---|---|
| `context.db_session` | 取得 SQLAlchemy Session | `db_session = context.db_session` |
| `context.table` | 讀取 Gherkin DataTable | `for row in context.table:` |

---

## 常用驗證技巧

### `getattr` 動態取得欄位值

```python
actual_value = getattr(website, db_field, None)
```

### f-string Assert 訊息

```python
assert deployment.progress_percentage == progress, \
    f"預期進度 {progress}%，實際 {deployment.progress_percentage}%"
```

### DataTable 逐列驗證

```python
for row in context.table:
    expected_step = row['stepName']
    matching_log = next(
        (l for l in logs if l.step_name == expected_step),
        None
    )
    assert matching_log is not None, f"找不到步驟 {expected_step}"
```

---

## Critical Rules（程式碼範例）

### R1: 使用 Repository 查詢

```python
# ✅ 正確：使用 Repository
deployment = repository.find_by_website_id(website_id)

# ❌ 錯誤：直接使用 Session
deployment = context.db_session.query(Deployment).filter_by(...).first()
```

### R3: 驗證 Aggregate 存在性

```python
# ✅ 正確：先檢查存在
deployment = repository.find_by_website_id(website_id)
assert deployment is not None, f"找不到部署記錄"
assert deployment.progress_percentage == 25
```

### R6: Assert 訊息要清晰

```python
# ✅ 正確：清晰的訊息
assert deployment.progress_percentage == progress, \
    f"預期進度 {progress}%，實際 {deployment.progress_percentage}%"

# ❌ 錯誤：沒有訊息
assert deployment.progress_percentage == progress
```

### R7: 不使用 context.last_response

```python
# ✅ 正確：從資料庫查詢
deployment = repository.find_by_website_id(website_id)

# ❌ 錯誤：使用 HTTP response
response = context.last_response
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── aggregate_then/
    ├── deployment_progress.py
    ├── deployment_log_contains.py
    ├── website_status.py
    ├── website_credentials.py
    ├── website_urls.py
    └── deployment_completed_at.py
```

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
