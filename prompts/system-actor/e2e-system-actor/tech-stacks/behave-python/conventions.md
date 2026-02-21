# Conventions (behave-python)

## File Naming
- 所有 Python 檔案使用 **snake_case** 命名，副檔名 `.py`
- 範例：`create_website.py`, `fake_nginx.py`, `domain_service.py`

## Module System
- 每個目錄需要 `__init__.py` 做為 Python package 標記
- 在 `__init__.py` 中明確匯入（explicit imports）公開介面

## Step Definition Syntax

```python
from behave import given, when, then


@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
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
| `context.ids` | 測試中產生的 ID 對應字典 |
| `context.last_error` | 上一個 Command 執行時捕獲的例外（成功時為 None） |
| `context.last_response` | 上一個 Query 的回傳值 |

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

## Service
- Service 類別透過 `__init__` 建構子注入依賴（Constructor Injection）
- 業務邏輯統一放在 `execute()` 方法

```python
class CreateWebsiteService:
    def __init__(self, website_repo, nginx_port):
        self.website_repo = website_repo
        self.nginx_port = nginx_port

    def execute(self, command):
        ...
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
