# 01 - Feature-to-Step-Definition Template: Code Patterns

## Behave Import 與裝飾器語法

```python
from behave import given, when, then
```

### 裝飾器範例

```python
@given('系統中有以下網站：')
def step_impl(context):
    pass

@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    pass

@then('網站 "{website_id}" 的 status 應為 "{expected_status}"')
def step_impl(context, website_id, expected_status):
    pass
```

---

## 函數簽名

```python
def step_impl(context, ...):
    # 第一個參數必須是 context
    # 後接從 pattern 解析的參數
    pass
```

---

## Context 狀態欄位（System-Actor E2E 版本）

```python
# ${FEATURE_DIR}/environment.py - before_scenario 初始化

# 狀態
context.last_error = None          # When 寫入（Exception）、Then 讀取
context.last_result = None         # When 寫入（Service 回傳值）、Then 讀取
context.domain_events = []         # Service emit 的事件自動收集
context.ids = {}                   # 名稱 → ID 映射
context.memo = {}                  # 其他臨時狀態

# 依賴
context.db_session = _SessionLocal()                # SQLAlchemy Session
context.event_collector = InMemoryEventCollector()   # 事件收集器
context.repos = SimpleNamespace()                    # Repositories
context.services = SimpleNamespace()                 # Domain Services
context.external = SimpleNamespace()                 # External Service Fakes
```

---

## Behave 參數語法

```python
from behave import when

# 字串參數：使用引號
@when('系統為網站 "{website_id}" 配置基礎設施，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_id, cpu, memory, storage, infra_type):
    # website_id: str (自動解析)
    # cpu: int (由 :d 指定)
    # memory: str, storage: str, infra_type: str
    pass

# 參數類型標記：
# {param}      - 字串（預設）
# {param:d}    - 整數
# {param:f}    - 浮點數
# {param:w}    - 單字（不含空格）
# "{param}"    - 帶引號的字串
```

---

## DataTable / DocString

```python
# DataTable
@given('系統中有以下網站：')
def step_impl(context):
    # context.table 自動填充
    for row in context.table:
        website_id = row['websiteId']
        site_name = row['siteName']
        # ...

# DocString
@given('網站 "{website_id}" 的設定為：')
def step_impl(context, website_id):
    # context.text 自動填充
    config = context.text
    # ...
```

---

## 掃描現有 Step Definitions 指令

```bash
# 列出所有現有的 Step Definition 檔案
find ${STEP_DEFINITIONS_DIR} -type f -name "*.py"

# 或使用 grep 搜尋所有 @given, @when, @then 裝飾器
grep -r "@given\|@when\|@then" ${STEP_DEFINITIONS_DIR}/
```

---

## 常見 Step Definition 範例（System-Actor E2E 版本）

### Aggregate Given（建立前置資料 - 寫入 DB）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/website.py

from behave import given


@given('系統中有以下網站：')
def step_impl(context):
    """
    TODO: [事件風暴部位: Aggregate - Website]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    TODO: 使用 SQLAlchemy 寫入真實 PostgreSQL
    TODO: 參考 Aggregate/Table: websites
    """
    pass
```

### Aggregate Given（外部服務狀態設定）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_given/wordpress_status.py

from behave import given


@given('網站 "{website_id}" 的 WordPress 狀態為 "{status}"')
def step_impl(context, website_id, status):
    """
    TODO: [事件風暴部位: External Service State - WordPress]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    TODO: 設定 context.external.wordpress 的 Fake 狀態
    """
    pass
```

### System Command（直接呼叫 Domain Service）

```python
# ${STEP_DEFINITIONS_DIR}/system_commands/configure_dns.py

from behave import when


@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    """
    TODO: [事件風暴部位: System Command - ConfigureDNS]
    TODO: 參考 System-Command-Handler.md 實作
    TODO: 從 context.services 取得 Domain Service
    TODO: 使用 try/except 呼叫 service.execute()
    """
    pass
```

### Success/Failure（驗證 Exception 狀態）

```python
# ${STEP_DEFINITIONS_DIR}/common_then/success.py

from behave import then


@then("操作成功")
def step_impl(context):
    """
    TODO: 參考 Success-Failure-Handler.md 實作
    TODO: 驗證 context.last_error is None
    """
    pass
```

### Aggregate Then（驗證 DB 狀態）

```python
# ${STEP_DEFINITIONS_DIR}/aggregate_then/website_status.py

from behave import then


@then('網站 "{website_id}" 的 status 應為 "{expected_status}"')
def step_impl(context, website_id, expected_status):
    """
    TODO: [事件風暴部位: Aggregate - Website]
    TODO: 參考 Aggregate-Then-Handler.md 實作
    TODO: 使用 SQLAlchemy 從 PostgreSQL 查詢驗證
    TODO: 參考 Aggregate/Table: websites
    """
    pass
```

### Event Then（驗證領域事件）

```python
# ${STEP_DEFINITIONS_DIR}/event_then/deployment_completed.py

from behave import then


@then('應觸發 DeploymentCompleted 事件：')
def step_impl(context):
    """
    TODO: [事件風暴部位: Domain Event - DeploymentCompleted]
    TODO: 參考 Event-Then-Handler.md 實作
    TODO: 從 context.domain_events 取得事件
    TODO: 驗證事件類型與欄位
    """
    pass
```

---

## `__init__.py` 顯式匯入註冊（R10）

```python
# ${STEP_DEFINITIONS_DIR}/__init__.py

# Aggregate Given
from .aggregate_given import website
from .aggregate_given import wordpress_status

# System Commands
from .system_commands import configure_dns

# Aggregate Then
from .aggregate_then import website_status

# Event Then
from .event_then import deployment_completed

# Common Then
from .common_then import success
```

若新建了 `${STEP_DEFINITIONS_DIR}/system_commands/configure_dns.py`，
則在 `__init__.py` 的 `# System Commands` 區塊中加入：
```python
from .system_commands import configure_dns
```

---

## 專案結構

> 通用結構請參閱：
> - **共用結構**：`prompts/shared/project-structure.core.md`
> - **FastAPI 特定結構**：`prompts/rules/tech-stacks/fastapi-python/project-structure.patterns.md`

**System-Actor 領域範例**（.py 副檔名）：

```
app/services/
├── website_service.py         # User-Actor Service（已存在）
└── ${SERVICE_MODULE}/         # System-Actor Domain Services
    ├── __init__.py
    ├── provision_infrastructure_service.py
    ├── install_wordpress_service.py
    ├── configure_wordpress_service.py
    └── configure_dns_service.py

app/ports/                     # Port Interfaces
├── event_collector.py         # EventCollector + DomainEvent
├── infrastructure_port.py     # InfrastructurePort
├── wordpress_port.py          # WordPressPort
└── dns_port.py                # DNSPort

${HELPERS_DIR}/                # 測試輔助工具（Fake 實作）
├── in_memory_event_collector.py
├── fake_infrastructure.py
├── fake_wordpress.py
└── fake_dns.py
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
