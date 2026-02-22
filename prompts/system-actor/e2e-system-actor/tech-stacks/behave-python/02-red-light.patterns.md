# 02 - Red Light: Code Patterns

## Step Definition 完整範例

### When + System Command（排除 NotImplementedError）

```python
# ${STEP_DEFINITIONS_DIR}/system_commands/configure_dns.py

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

### 錯誤範例（捕獲所有異常）

```python
# ❌ 錯誤：捕獲所有異常（包括 NotImplementedError → 失敗路徑意外通過）
@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    try:
        result = service.execute(website_id=website_id)
    except Exception as e:  # NotImplementedError 也被捕獲 → 假紅燈
        context.last_error = e

# ❌ 錯誤：測試邏輯不完整
@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    pass
```

### Context 依賴取得

```python
# ✅ 正確：從 context 取得
@when('...')
def step_impl(context, ...):
    service = context.services.configure_dns
    db_session = context.db_session

# ❌ 錯誤：使用 fixture 參數
@when('...')
def step_impl(context, ..., db_session):  # 錯誤！Behave 不支援
    pass
```

### Context 跨步驟傳遞資料

```python
# Given
context.ids[website_name] = website_id

# When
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

# Then
assert context.last_error is None, \
    f"預期成功，但拋出例外：{context.last_error}"
```

---

## Domain Service 介面（raise NotImplementedError）

```python
# ${SRC_DIR}/services/configure_dns_service.py

from app.ports.event_collector import EventCollector
from app.ports.dns_port import DNSPort
from app.repositories.website_repository import WebsiteRepository
from app.repositories.deployment_repository import DeploymentRepository
from app.repositories.deployment_log_repository import DeploymentLogRepository


class ConfigureDNSService:
    """設定 DNS - System-Actor Domain Service"""

    def __init__(
        self,
        website_repo: WebsiteRepository,
        deployment_repo: DeploymentRepository,
        deployment_log_repo: DeploymentLogRepository,
        dns_port: DNSPort,
        event_collector: EventCollector,
    ):
        self.website_repo = website_repo
        self.deployment_repo = deployment_repo
        self.deployment_log_repo = deployment_log_repo
        self.dns_port = dns_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        """執行 DNS 設定"""
        raise NotImplementedError  # 紅燈：尚未實作
```

---

## Port Interface（ABC）

```python
# app/ports/dns_port.py

from abc import ABC, abstractmethod


class DNSPort(ABC):
    @abstractmethod
    def create_record(self, subdomain: str, target: str) -> dict:
        """建立 DNS 記錄"""
        pass

    @abstractmethod
    def check_exists(self, subdomain: str) -> bool:
        """檢查 DNS 記錄是否存在"""
        pass
```

---

## Fake 實作

```python
# ${HELPERS_DIR}/fake_dns.py


class FakeDNS:
    """DNS Fake 實作（測試用）"""

    def __init__(self):
        self._records = {}

    def create_record(self, subdomain: str, target: str) -> dict:
        self._records[subdomain] = target
        return {"subdomain": subdomain, "target": target}

    def check_exists(self, subdomain: str) -> bool:
        return subdomain in self._records

    # === 測試用方法 ===

    def set_existing_records(self, subdomains: list[str]) -> None:
        """設定已存在的 DNS 記錄（Given 步驟使用）"""
        for subdomain in subdomains:
            self._records[subdomain] = "existing"
```

---

## `__init__.py` 註冊範例

```python
# ${STEP_DEFINITIONS_DIR}/__init__.py

# Aggregate Given
from .aggregate_given import website

# System Commands
from .system_commands import configure_dns

# Aggregate Then
from .aggregate_then import website_status

# Common Then
from .common_then import success
```

---

## Environment.py 更新（紅燈階段）

紅燈階段需要在統一 environment.py 的 `before_scenario()` 中新增：
1. **Repositories**：新增此 feature 需要的 Repository 到 `context.repos`
2. **Fakes**：新增此 feature 需要的 Fake 到 `context.external`
3. **Domain Services**：新增此 feature 的 Service 到 `context.services`（注入 Repos + Fakes + EventCollector）
4. **API Client（若尚未存在）**：初始化 `context.api_client = TestClient(app)`、`context.jwt_helper = JwtHelper()`、`context.last_response = None`

helpers 放在 `${HELPERS_DIR}/`（統一目錄），environment.py 透過 `from helpers.xxx import Xxx` 匯入。

---

## Behave 測試執行指令

```bash
# 執行該 feature 的測試，確認達到紅燈狀態
behave ${FEATURE_DIR}/configure-dns.feature

# 執行所有未標記 @ignore 的測試（回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

### 預期紅燈輸出

```bash
$ behave ${FEATURE_DIR}/configure-dns.feature

Feature: ConfigureDNS
  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING
    Scenario: 狀態不正確時操作失敗
      Given 系統中有以下網站：                              # Passed
      When 系統為網站 "WEB-002" 設定 DNS                   # Failed（NotImplementedError → AssertionError）
      Then 操作失敗                                        # Skipped

  Rule: 後置（狀態）- 應記錄一筆 DeploymentLog
    Scenario: 設定 DNS 成功後記錄部署日誌
      Given 系統中有以下網站：                              # Passed
      When 系統為網站 "WEB-001" 設定 DNS                   # Failed（NotImplementedError → AssertionError）
      Then 操作成功                                        # Skipped

Failing scenarios:
  全部 Scenario 都因為 NotImplementedError → AssertionError 而 Failed

0 scenarios passed, N failed, 0 error
```

---

## Testcontainers 參考

environment.py 必須使用 Testcontainers 啟動 PostgreSQL：

```python
from testcontainers.postgres import PostgresContainer

def before_all(context):
    context.postgres = PostgresContainer("postgres:15")
    context.postgres.start()
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
