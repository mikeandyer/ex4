# Bridge-Command-Handler (Orchestrator E2E Behave Version)

## Trigger
When 語句描述**系統對「已建立的」資源執行 Orchestrator 操作**

**識別規則**：
- 語句中包含「已建立的」+ 資源名稱（而非 ID）
- 動作主體是「系統」
- 描述的是一個**編排流程**（串接多個 Domain Services），而非單一操作
- 常見句型（非窮舉）：「系統對已建立的網站 "..." 執行部署流程」

**通用判斷**：如果 When 是 Orchestrator 執行編排流程，且使用資源名稱（非 ID）來識別，就使用此 Handler

## 與 System-Command-Handler 的差異

| 面向 | System-Command-Handler | Bridge-Command-Handler |
|------|----------------------|----------------------|
| ID 來源 | Gherkin 參數直接帶 ID（如 "WEB-001"） | **context.ids[name] 查找動態 ID** |
| 呼叫對象 | 單一 Domain Service | **Orchestrator Service（串接多個 Services）** |
| 前置動作 | 無 | **Name → ID 查找 + 可能需要 DB 查詢取得相關屬性** |
| 使用場景 | System-Actor Feature（直接用 ID） | **Orchestrator Feature（Background 產生動態 ID）** |

## Task
從 context.ids 查找動態 ID → 呼叫 Orchestrator Service

---

## 實作流程

### 步驟

1. **從 Gherkin 參數取得資源名稱**（如 `website_name = "My Blog"`）
2. **從 context.ids 查找動態 ID**（如 `website_id = context.ids["My Blog"]`）
3. **若找不到 ID，raise ValueError**（表示 Background 步驟未正確執行）
4. **（可選）從 DB 查詢相關屬性**（如需要 subdomain，可從 Repository 查詢）
5. **從 context.services 取得 Orchestrator Service**
6. **使用 try/except 呼叫 service.execute()**
7. **成功時：儲存 result 到 context.last_result，清空 context.last_error**
8. **失敗時：儲存 exception 到 context.last_error，清空 context.last_result**

---

## 關鍵概念

### 1. Name → ID 查找（Bridge 的核心）

```python
# Background 步驟（User-Actor）已透過 API 建立資源，ID 存在 context.ids 中
# 例如：When user "Alice" creates a website with name "My Blog"
#       → POST /api/v1/websites → response 的 ID 被存入 context.ids["My Blog"]

website_id = context.ids.get(website_name)
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID，請確認 Background 步驟正確執行")
```

### 2. Try/Except 執行模式（與 System-Command-Handler 相同）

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

### 3. 不在 When 中驗證

```python
# ✅ 正確：不驗證，只儲存
context.last_result = result

# ❌ 錯誤：在 When 中驗證
assert result is not None
```

---

## Pattern Examples (Python Behave)

### Pattern 1: 執行部署流程（多參數）

```gherkin
When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
```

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

### Pattern 2: 執行簡單編排（單參數）

```gherkin
When 系統對已建立的網站 "My Blog" 執行備份流程
```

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

### Pattern 3: 需要從 DB 查詢相關屬性

```gherkin
When 系統對已建立的網站 "My Blog" 執行完整部署流程
```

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

## Critical Rules

### R1: 必須從 context.ids 查找 ID
不能硬編碼 ID，必須使用 Bridge 模式（name → ID）。

```python
# ✅ 正確：從 context.ids 查找
website_id = context.ids.get(website_name)

# ❌ 錯誤：硬編碼 ID
website_id = "WEB-001"
```

### R2: 找不到 ID 時 raise ValueError
不能忽略，必須明確報錯。

```python
# ✅ 正確：明確報錯
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")

# ❌ 錯誤：忽略（會導致後續操作失敗，錯誤訊息不明確）
service.execute(website_id=None)
```

### R3: NotImplementedError 必須轉為 AssertionError
與 System-Command-Handler 相同。

```python
# ✅ 正確
except NotImplementedError:
    raise AssertionError("Not yet implemented")

# ❌ 錯誤
except NotImplementedError:
    raise  # Behave 顯示 Error 而非 Failed
```

### R4: 從 context.services 取得 Orchestrator Service
不自己建立 Service instance。

```python
# ✅ 正確
service = context.services.deployment_pipeline

# ❌ 錯誤
service = DeploymentPipelineService(...)
```

### R5: 不在 When 中驗證
When 只執行操作，不做 assert。

### R6: Orchestrator Service 使用 execute() 方法
統一介面，與 System-Actor Services 一致。

---

## File Organization

```
specs/features/steps/
└── orchestrator_commands/           # Orchestrator Bridge Commands
    ├── deployment_pipeline.py       # 執行部署流程
    └── {other_pipeline}.py          # 其他編排流程
```

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
