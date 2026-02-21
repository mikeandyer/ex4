# Conventions (behave-python) — Orchestrator

## File Naming
- 所有 Python 檔案使用 **snake_case** 命名，副檔名 `.py`
- 範例：`deployment_pipeline.py`, `setup_website.py`, `bridge_aggregate_exact.py`

## Module System
- 每個目錄需要 `__init__.py` 做為 Python package 標記
- 在 `__init__.py` 中明確匯入（explicit imports）公開介面

## Step Definition Syntax

```python
from behave import given, when, then


@when('系統對已建立的網站 "{website_name}" 執行部署流程')
def step_impl(context, website_name):
    ...
```

- 使用 `from behave import given, when, then` 匯入裝飾器
- 裝飾器語法：`@given('...')`, `@when('...')`, `@then('...')`
- 函式名稱統一使用 `step_impl`

## Context Object
Behave 的 `context` 物件掛載測試所需的共用資源：

| 屬性 | 說明 |
|------|------|
| `context.db_session` | SQLAlchemy Session |
| `context.services` | Service 實例字典 |
| `context.external` | 外部服務 Fake 實例字典 |
| `context.repos` | Repository 實例字典 |
| `context.ids` | 測試中產生的 ID 對應字典（**Bridge 模式核心**） |
| `context.last_error` | 上一個 Command 執行時捕獲的例外（成功時為 None） |
| `context.last_result` | 上一個 Command 的回傳值 |
| `context.last_response` | 上一個 Query 的 HTTP Response |
| `context.api_client` | TestClient 實例（HTTP API 呼叫） |
| `context.jwt_helper` | JWT Token 產生器 |

## Bridge Pattern（Orchestrator 專用）

Orchestrator 測試的核心模式是 **Name → ID 查找**（Bridge）：

```python
# Background 步驟（User-Actor）透過 API 建立資源，ID 存在 context.ids 中
# 例如：When user "Alice" creates a website with name "My Blog"
#       → POST /api/v1/websites → response 的 ID 被存入 context.ids["My Blog"]

website_id = context.ids.get(website_name)
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")
```

所有 Bridge Step 都遵循此模式：
- **Bridge Command**：context.ids[name] → ID → context.services.xxx.execute()
- **Bridge Given**：context.ids[name] → ID → context.external.xxx.set_xxx()
- **Bridge Query**：context.ids[name] → ID → context.api_client.get()

## Parameter Types
- 整數：`{param:d}` → 自動轉型為 `int`
- 浮點數：`{param:f}` → 自動轉型為 `float`
- 字串：`"{param}"` → 自動為 `str`

## DataTable & DocString
- DataTable：透過 `context.table` 取得，每列為一個 `Row` 物件
- DocString：透過 `context.text` 取得，為多行字串

## Test Runner

```bash
# 執行所有測試（排除 @ignore 標記）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# 執行特定 Feature（Orchestrator）
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature

# 執行特定 Rule
behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --name "管線隔離"
```

## ORM
- 使用 **SQLAlchemy** 做為 ORM
- 新增/更新使用 `session.merge(entity)` + `session.commit()`
- 查詢使用 `session.query(Model).filter(...)` 或 `session.get(Model, id)`

## Dependency Management
- 依賴清單記錄在 `requirements.txt`
- 安裝指令：`pip install -r requirements.txt`

## Port Interface
- 使用 Python ABC（Abstract Base Class）定義 Port 介面
- 所有方法標記 `@abstractmethod`

```python
from abc import ABC, abstractmethod


class NginxPort(ABC):
    @abstractmethod
    def add_route(self, domain: str, target: str) -> None:
        ...
```

## Fake Implementation
- Fake 類別繼承自對應的 Port ABC
- 實作所有 `@abstractmethod` 方法

```python
class FakeNginx(NginxPort):
    def __init__(self):
        self.routes = {}

    def add_route(self, domain: str, target: str) -> None:
        self.routes[domain] = target
```

## Service（Orchestrator Pipeline）
- Orchestrator Service（Pipeline）透過 `__init__` 建構子注入**其他 Domain Services**（不是 Ports）
- 業務邏輯統一放在 `execute()` 方法

```python
class DeploymentPipeline:
    def __init__(self, start_deployment, provision_infrastructure, ...):
        self.start_deployment = start_deployment
        self.provision_infrastructure = provision_infrastructure
        ...

    def execute(self, website_id: str, **kwargs) -> None:
        ...
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
