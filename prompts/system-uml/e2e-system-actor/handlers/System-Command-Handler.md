# System-Command-Handler (System-Actor E2E Behave Version)

## Trigger
When 語句描述**系統執行內部操作**（System Command）

**識別規則**:
- 動作主體是「系統」而非「用戶」
- 描述系統自動執行的內部流程
- 常見句型（非窮舉）：「系統為網站...配置」「系統為網站...安裝」「系統為網站...設定」

**通用判斷**: 如果 When 是系統自動執行的內部操作（不經過 HTTP API），就使用此 Handler

## Task
直接呼叫 Domain Service 方法（不經過 HTTP）

## Key Difference（與 User-Actor 的差異）
- **User-Actor Command**: 透過 HTTP POST/PUT/DELETE 調用 API Endpoint
- **System-Actor Command**: 直接呼叫 Domain Service 方法，不經過 HTTP 層

## E2E 特色
- 從 context.services 取得 Domain Service 實例
- 直接呼叫 service 方法（不使用 HTTP）
- 使用 try/except 捕獲業務異常（**必須將 `NotImplementedError` 轉為 `AssertionError`**）
- 將結果存入 context.last_result 或將異常存入 context.last_error
- Domain Events 自動收集到 context.domain_events

---

## 實作流程

System-Command-Handler 的任務是**直接呼叫 Domain Service 執行系統內部操作**。

### 步驟

1. **從 context.services 取得對應的 Service 實例**
2. **準備參數**（從 Gherkin 語句提取）
3. **使用 try/except 呼叫 Service 方法**
4. **成功時：儲存 result 到 context.last_result，清空 context.last_error**
5. **失敗時：儲存 exception 到 context.last_error，清空 context.last_result**
6. **不做任何 assert**（交給 Then 步驟驗證）

---

## 關鍵概念

### 1. 從 Context 取得 Service

```python
# 從 context.services 取得 Domain Service
service = context.services.configure_wordpress
```

### 2. Try/Except 執行模式

```python
try:
    result = service.execute(website_id)
    context.last_result = result
    context.last_error = None
except NotImplementedError:
    raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
except Exception as e:
    context.last_error = e
    context.last_result = None
```

### 3. 不驗證結果

```python
# ✅ 正確：不驗證，只儲存
context.last_result = result

# ❌ 錯誤：在 When 中驗證
assert result is not None  # 應該在 Then 中驗證
```

---

## Pattern Examples (Python Behave)

### Pattern 1: 配置基礎設施（帶多參數）

```gherkin
When 系統為網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
```

```python
from behave import when


@when('系統為網站 "{website_id}" 配置基礎設施，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_id, cpu, memory, storage, infra_type):
    service = context.services.provision_infrastructure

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
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

### Pattern 2: 安裝 WordPress（單參數）

```gherkin
When 系統為網站 "WEB-001" 安裝 WordPress
```

```python
from behave import when


@when('系統為網站 "{website_id}" 安裝 WordPress')
def step_impl(context, website_id):
    service = context.services.install_wordpress

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

### Pattern 3: 設定 WordPress（單參數）

```gherkin
When 系統為網站 "WEB-001" 設定 WordPress
```

```python
from behave import when


@when('系統為網站 "{website_id}" 設定 WordPress')
def step_impl(context, website_id):
    service = context.services.configure_wordpress

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

### Pattern 4: 設定 DNS（單參數）

```gherkin
When 系統為網站 "WEB-001" 設定 DNS
```

```python
from behave import when


@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    service = context.services.configure_dns

    try:
        result = service.execute(website_id=website_id)
        context.last_result = result
        context.last_error = None
    except NotImplementedError:
        raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
    except Exception as e:
        context.last_error = e
        context.last_result = None
```

---

## Service 設計原則

### 每個 ES Command 對應一個 Service

依 Feature 群組放入子目錄，確保可擴展性：

```
app/services/
├── website_service.py                    # 已存在（user-actor）
└── ${SERVICE_MODULE}/                     # 匹配 API endpoint 名稱
    ├── __init__.py
    ├── provision_infrastructure_service.py   # ProvisionInfrastructure
    ├── install_wordpress_service.py          # InstallWordPress
    ├── configure_wordpress_service.py        # ConfigureWordPress
    └── configure_dns_service.py              # ConfigureDNS
```

### Service 結構

```python
# ${SERVICES_DIR}/configure_wordpress_service.py

class ConfigureWordPressService:
    """設定 WordPress - System-Actor Domain Service"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        deployment_repo: DeploymentRepository,
        deployment_log_repo: DeploymentLogRepository,
        wordpress_port: WordPressPort,
        event_collector: EventCollector,
    ):
        self.website_repo = website_repo
        self.deployment_repo = deployment_repo
        self.deployment_log_repo = deployment_log_repo
        self.wordpress_port = wordpress_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        """執行 WordPress 設定"""
        raise NotImplementedError  # 紅燈：尚未實作
```

### Port/Adapter Pattern

Domain Service 依賴 Port Interface，測試注入 Fake Implementation：

```python
# app/ports/wordpress_port.py
from abc import ABC, abstractmethod

class WordPressPort(ABC):
    @abstractmethod
    def check_status(self, website_id: str) -> str:
        pass

    @abstractmethod
    def configure(self, website_id: str, site_name: str, theme: str) -> dict:
        pass
```

---

## Context Service 初始化

在 `environment.py` 的 `before_scenario` 中初始化 Services：

```python
def before_scenario(context, scenario):
    # ... db_session 初始化 ...

    # 初始化 Repositories
    context.repos = SimpleNamespace(
        website=WebsiteRepository(context.db_session),
        deployment=DeploymentRepository(context.db_session),
        deployment_log=DeploymentLogRepository(context.db_session),
    )

    # 初始化外部服務 Fakes
    context.external = SimpleNamespace(
        infrastructure=FakeInfrastructure(),
        wordpress=FakeWordPress(),
        dns=FakeDNS(),
        database=FakeDatabase(),
    )

    # 初始化 Domain Services
    context.services = SimpleNamespace(
        provision_infrastructure=ProvisionInfrastructureService(
            website_repo=context.repos.website,
            deployment_repo=context.repos.deployment,
            deployment_log_repo=context.repos.deployment_log,
            infrastructure_port=context.external.infrastructure,
            event_collector=context.event_collector,
        ),
        install_wordpress=InstallWordPressService(...),
        configure_wordpress=ConfigureWordPressService(...),
        configure_dns=ConfigureDNSService(...),
    )
```

---

## Critical Rules

### R1: 不使用 HTTP
System-Actor 的 When 步驟直接呼叫 Service 方法，不經過 HTTP。

```python
# ✅ 正確：直接呼叫 Service
result = context.services.configure_dns.execute(website_id)

# ❌ 錯誤：使用 HTTP
response = context.api_client.post("/api/v1/deploy/configure-dns", ...)
```

### R2: 使用 try/except 包裹（排除 NotImplementedError）
所有 Service 呼叫都必須用 try/except，將結果或異常存入 context。**必須在 `except Exception` 之前加上 `except NotImplementedError`，並轉為 `AssertionError`**，確保紅燈階段 Behave 顯示 Failed（非 Error）。

```python
# ✅ 正確：try/except
try:
    result = service.execute(website_id)
    context.last_result = result
    context.last_error = None
except NotImplementedError:
    raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
except Exception as e:
    context.last_error = e
    context.last_result = None

# ❌ 錯誤：沒有 try/except
result = service.execute(website_id)  # 異常會直接導致測試 crash
```

### R3: 不在 When 中驗證
When 步驟只執行操作，不做任何 assert。

```python
# ✅ 正確：不驗證
context.last_result = result

# ❌ 錯誤：在 When 中驗證
assert result is not None  # 應在 Then 驗證
```

### R4: 從 context.services 取得 Service
不自己創建 Service instance。

```python
# ✅ 正確：從 context.services 取得
service = context.services.configure_wordpress

# ❌ 錯誤：自己創建
service = ConfigureWordPressService(...)
```

### R5: Domain Events 自動收集
Service 內部透過 EventCollector 發送事件，自動收集到 context.domain_events。

```python
# Service 內部（綠燈階段實作）：
self.event_collector.emit(DeploymentCompletedEvent(...))

# Then 步驟驗證：
events = context.domain_events  # 自動包含所有已發送的事件
```

### R6: NotImplementedError 必須轉為 AssertionError
`NotImplementedError` 代表「尚未實作」，不是業務邏輯的失敗。必須：
1. **不被 `except Exception` 捕獲**（否則失敗路徑意外通過）
2. **轉為 `AssertionError`**（確保 Behave 顯示 **Failed** 而非 **Error**）

```python
# ✅ 正確：捕獲 NotImplementedError 並轉為 AssertionError
try:
    result = service.execute(website_id)
    context.last_result = result
    context.last_error = None
except NotImplementedError:
    raise AssertionError("Not yet implemented")  # 轉為 AssertionError → Behave 顯示 Failed（非 Error）
except Exception as e:
    context.last_error = e
    context.last_result = None

# ❌ 錯誤：直接 raise（Behave 顯示 Error 而非 Failed）
except NotImplementedError:
    raise  # Behave 會顯示 Error，不是 Failed

# ❌ 錯誤：捕獲所有異常（包括 NotImplementedError）
try:
    result = service.execute(website_id)
except Exception as e:  # NotImplementedError 也會被捕獲 → 失敗路徑意外通過
    context.last_error = e
```

### R7: Service 方法命名
所有 System-Actor Service 使用 `execute()` 方法名（統一介面）。

```python
# ✅ 正確：統一使用 execute()
service.execute(website_id=website_id)

# ❌ 錯誤：不同的方法名
service.configure_wordpress(website_id)
service.run(website_id)
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── system_commands/          # System-Actor Command Step Definitions
    ├── provision_infrastructure.py
    ├── install_wordpress.py
    ├── configure_wordpress.py
    └── configure_dns.py
```

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
