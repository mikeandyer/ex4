# Bridge-Command-Handler — Code Patterns (behave-python)

> 對應核心文件：`handlers/Bridge-Command-Handler.core.md`

## Name → ID 查找

```python
# Background 步驟（User-Actor）已透過 API 建立資源，ID 存在 context.ids 中
# 例如：When user "Alice" creates a website with name "My Blog"
#       → POST /api/v1/websites → response 的 ID 被存入 context.ids["My Blog"]

website_id = context.ids.get(website_name)
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID，請確認 Background 步驟正確執行")
```

## Try/Except 執行模式

```python
try:
    result = service.execute(website_id=website_id, **kwargs)
    context.last_result = result
    context.last_error = None
except NotImplementedError:
    raise AssertionError("Not yet implemented")
except Exception as e:
    context.last_error = e
    context.last_result = None
```

## 不在 When 中驗證

```python
# 正確：不驗證，只儲存
context.last_result = result

# 錯誤：在 When 中驗證
assert result is not None
```

---

## Pattern 1: 執行部署流程（多參數）

```python
from behave import when


@when('系統對已建立的網站 "{website_name}" 執行部署流程，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_name, cpu, memory, storage, infra_type):
    """[事件風暴部位: Orchestrator Command - DeploymentPipeline]"""

    # Bridge: Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 從 context.services 取得 Orchestrator Service
    service = context.services.deployment_pipeline

    try:
        result = service.execute(
            website_id=website_id,
            cpu=cpu,
            memory=memory,
            storage=storage,
            infrastructure_type=infra_type,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

## Pattern 2: 執行簡單編排（單參數）

```python
from behave import when


@when('系統對已建立的網站 "{website_name}" 執行備份流程')
def step_impl(context, website_name):
    """[事件風暴部位: Orchestrator Command - BackupPipeline]"""

    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    service = context.services.backup_pipeline

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

## Pattern 3: 需要從 DB 查詢相關屬性

```python
from behave import when


@when('系統對已建立的網站 "{website_name}" 執行完整部署流程')
def step_impl(context, website_name):
    """[事件風暴部位: Orchestrator Command - FullDeployment]"""

    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # （可選）從 DB 查詢相關屬性
    website = context.repos.website.find_by_id(website_id)
    subdomain = website.subdomain if website else None

    service = context.services.full_deployment

    try:
        result = service.execute(
            website_id=website_id,
            subdomain=subdomain,
        )
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

---

## Critical Rules 程式碼範例

### R1: 必須從 context.ids 查找 ID

```python
# 正確：從 context.ids 查找
website_id = context.ids.get(website_name)

# 錯誤：硬編碼 ID
website_id = "WEB-001"
```

### R2: 找不到 ID 時 raise ValueError

```python
# 正確：明確報錯
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")

# 錯誤：忽略（會導致後續操作失敗，錯誤訊息不明確）
service.execute(website_id=None)
```

### R3: NotImplementedError 必須轉為 AssertionError

```python
# 正確
except NotImplementedError:
    raise AssertionError("Not yet implemented")

# 錯誤
except NotImplementedError:
    raise  # Behave 顯示 Error 而非 Failed
```

### R4: 從 context.services 取得 Orchestrator Service

```python
# 正確
service = context.services.deployment_pipeline

# 錯誤
service = DeploymentPipeline(...)
```

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── orchestrator_commands/           # Orchestrator Bridge Commands
    ├── __init__.py
    ├── deployment_pipeline.py       # 執行部署流程
    └── {other_pipeline}.py          # 其他編排流程
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
