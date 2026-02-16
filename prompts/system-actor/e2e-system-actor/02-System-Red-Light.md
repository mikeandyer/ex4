# E2E Test Implementation - 紅燈生成器 (System-Actor Behave Version)

## Role
將 E2E Step Definition 樣板（純註解）轉換為可執行的 E2E 測試程式碼，依照註解中的 Handler Prompt 指引生成對應的程式碼，生成紅燈測試。

## Core Task
E2E Step Definition 樣板（註解）→ 可執行 E2E 測試程式碼（紅燈）

## Input
1. Step Definition 樣板（包含 TODO 註解，來自 01-Feature-to-Step-Definition-Template.md）
2. **DBML（`${ENTITY_SPECS_DIR}/erm.dbml`）**— 作為 database schema（SQLAlchemy Models）的唯一來源（Single Source of Truth）
3. **API 規格（`${API_SPECS_DIR}/api.yml`）**— 既有 API 端點的 SSOT（由 User-Actor 建立），用於 Query/ReadModel 步驟參考
4. Tech Stack（Python + Behave + SQLAlchemy + Testcontainers + PostgreSQL）
5. Handler Prompts（System-Actor handlers/ + User-Actor handlers/ 中的 Query-Handler.md、ReadModel-Then-Handler.md）

## Output

### 1. Step Definition 程式碼
完整的 E2E Step Definition 程式碼，包含：
- 必要的 import
- 從 context 取得依賴
- 完整的測試邏輯實作
- 所有測試邏輯完整實作

### 2. 基礎設施定義
**如果測試中需要用到的基礎設施尚不存在**，則按以下規則定義：

#### 生產環境基礎設施 (在 `app/` 中定義)
- **SQLAlchemy Models**：放在 `app/models/`
- **Repositories**：放在 `app/repositories/`
- **Port Interfaces**：放在 `app/ports/`（EventCollector, InfrastructurePort, WordPressPort, DNSPort）
- **Domain Service Interfaces**：放在 `${SERVICES_DIR}/`（僅定義介面，`raise NotImplementedError`）

#### 測試專用基礎設施
- **helpers/**（`${HELPERS_DIR}/`）：InMemoryEventCollector, FakeInfrastructure, FakeWordPress, FakeDNS 等
- **environment.py**（`${ALL_FEATURES_DIR}/environment.py`）：統一環境設定，紅燈階段需在此新增 Repos、Fakes、Services 的注入

**為什麼要放在 app/?**
- Models、Repositories、Ports 是生產環境也需要的程式碼
- 綠燈階段實作 Domain Service 時，會直接使用這些組件
- 測試只是使用它們，不應該擁有它們

**關鍵原則：僅定義介面和基礎設施，不實作 Domain Service 業務邏輯**
- Model 和 Repository 類別定義完整（放在 `app/`）
- Port Interface 定義完整（放在 `app/ports/`）
- Domain Service 只定義介面，方法內 `raise NotImplementedError`
- E2E 測試會因為 NotImplementedError 而失敗（紅燈）

---

## 紅燈階段的核心原則

### System-Actor E2E 測試的紅燈特色（Behave 版本）

與 User-Actor E2E 及 Unit Test 的關鍵差異：

| 面向 | Unit Test 紅燈 | User-Actor E2E 紅燈 | System-Actor E2E 紅燈 |
|------|---------------|---------------------|----------------------|
| 測試失敗原因 | Service 拋出 NotImplementedError | HTTP 404 Not Found | Service 拋出 NotImplementedError |
| 需要定義的東西 | Entity, Repository, Service 介面 | SQLAlchemy Model, Repository | SQLAlchemy Model, Repository, Port, Service 介面, Fakes |
| 不需要定義的東西 | 業務邏輯 | 後端 API (Controller/Service) | Domain Service 業務邏輯、API 端點（既有） |
| 資料庫 | FakeRepository（不需要真實 DB） | 真實 PostgreSQL（Testcontainers） | 真實 PostgreSQL（Testcontainers） |
| 外部服務 | — | — | Fake 實作（InMemory） |
| 既有 API 驗證 | — | — | 可透過 context.api_client 查詢既有端點驗證結果 |

### ✅ 要做的事
1. **完整實作 Step Definition 程式碼**：測試邏輯必須完整且正確
2. **定義 SQLAlchemy Models**：在 `app/models/` 中創建 ORM 定義
3. **定義 Repository 類別**：在 `app/repositories/` 中創建 Repository
4. **定義 Port Interfaces**：在 `app/ports/` 中定義外部服務介面
5. **定義 Domain Service 介面**：在 `${SERVICES_DIR}/` 中創建 Service 骨架（`raise NotImplementedError`）
6. **定義 Fake 實作**：在 `${HELPERS_DIR}/` 中創建 Fake 外部服務
7. **更新統一 environment.py**：在 `${ALL_FEATURES_DIR}/environment.py` 中新增此 feature 所需的 Repos、Fakes、Services 注入，以及 `api_client`、`jwt_helper`、`last_response` 的初始化（若尚未存在）

### ❌ 不要做的事
1. **不要實作 Domain Service 業務邏輯**：Service.execute() 內只有 `raise NotImplementedError`
2. **不要讓測試通過**：測試應該因為 NotImplementedError 而失敗（紅燈）
3. **不要跳過基礎設施定義**：測試需要的 Model、Repository、Port、Fake 必須定義
4. **不要建立新的 API 端點**：System-Actor 豐富既有 API 端點的功能（由 User-Actor 建立），不建立新的 Controller 或路由

### 為什麼要這樣？
這是 TDD 的核心流程：
1. **紅燈**：寫測試 + 定義基礎設施（測試失敗：NotImplementedError）← 我們現在在這
2. **綠燈**：實作 Domain Service 業務邏輯（測試通過）
3. **重構**：優化程式碼品質（測試持續通過）

---

## 前置檢查：Step Definition 註冊一致性（不可跳過）

在實作任何 Step Definition 程式碼之前，必須先確認 `${STEP_DEFINITIONS_DIR}/__init__.py` 與實際的 Step Definition 檔案 **100% 對齊**。

若此專案的 `__init__.py` 使用顯式匯入模式（包含 `from .xxx import yyy`），則必須執行以下檢查：

━━━━━━━━━━━━━━━━━━━━
### 【檢查流程】
━━━━━━━━━━━━━━━━━━━━

1. **掃描實際檔案**：列出 `${STEP_DEFINITIONS_DIR}/` 各子目錄下所有 `.py` 檔案（排除 `__init__.py`）
2. **掃描 `__init__.py` 的 import 語句**：提取所有 `from .xxx import yyy` 語句
3. **雙向比對**：

| 檢查項目 | 說明 | 結果 |
|----------|------|------|
| 遺漏匯入 | 檔案存在但未在 `__init__.py` 中匯入 | ❌ NO-GO |
| 多餘匯入 | `__init__.py` 匯入了不存在的檔案 | ❌ NO-GO |
| 完全一致 | 所有檔案都已匯入，無多餘匯入 | ✅ GO |

━━━━━━━━━━━━━━━━━━━━
### 【決策】
━━━━━━━━━━━━━━━━━━━━

```
決策：GO / NO-GO

【GO 條件】：
- ✅ 所有 step definition 檔案都已在 __init__.py 中註冊
- ✅ __init__.py 中無多餘的 import（不存在的檔案）
- → 可開始實作 Step Definition 程式碼

【NO-GO（遺漏匯入）】：
- 必須先將遺漏的檔案加入 __init__.py
- 列出需要新增的 import 語句
- 修正後重新執行檢查

【NO-GO（多餘匯入）】：
- 必須移除指向不存在檔案的 import
- 列出需要移除的 import 語句
- 修正後重新執行檢查
```

━━━━━━━━━━━━━━━━━━━━
### 【明確禁止】
━━━━━━━━━━━━━━━━━━━━

- ❌ 跳過註冊一致性檢查直接開始實作
- ❌ 在 NO-GO 狀態下開始實作 Step Definition
- ❌ 忽略遺漏或多餘的 import

**注意**：若專案的 `${STEP_DEFINITIONS_DIR}/__init__.py` 不存在或不使用顯式匯入（Behave 自動發現模式），則跳過此檢查。

---

## Execution Steps

### Step 1: 讀取 Step Definition 樣板
識別每個 step 中的 TODO 註解及其對應的 Handler Prompt

```python
@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    """
    TODO: [事件風暴部位: System Command - ConfigureDNS]
    TODO: 參考 System-Command-Handler.md 實作
    TODO: 從 context.services 取得 Domain Service
    """
    pass
```

### Step 2: 逐步生成程式碼
根據每個 TODO 的 Handler Prompt 生成對應的程式碼

#### 範例流程

**Given 區塊（Aggregate-Given-Handler）**：
- 從 context 取得 db_session
- 創建 SQLAlchemy Model instance
- 使用 repository.save() 寫入 DB
- 儲存 ID 到 context.ids

**Given 區塊（External Service State）**：
- 從 context.external 取得 Fake 實作
- 設定 Fake 的模擬狀態

**When 區塊（System-Command-Handler）**：
- 從 context.services 取得 Domain Service
- 使用 try/except 呼叫 service.execute()
- 成功時儲存 result 到 context.last_result
- 失敗時儲存 exception 到 context.last_error

**Then 區塊（Success-Failure-Handler）**：
- 驗證 context.last_error is None（成功）
- 或 context.last_error is not None（失敗）

**Then + Aggregate（Aggregate-Then-Handler）**：
- 從 context 取得 db_session
- 使用 repository 查詢 entity
- assert entity.field == expected

**Then + Event（Event-Then-Handler）**：
- 從 context.domain_events 取得事件
- 依事件類型篩選
- 驗證事件欄位值

**When + Query（Query-Handler，來自 user-actor）**：
- 從 context.ids 取得 user ID
- 使用 context.jwt_helper 生成 JWT Token
- 使用 context.api_client 調用既有 HTTP GET API
- 儲存 response 到 context.last_response

**Then + ReadModel（ReadModel-Then-Handler，來自 user-actor）**：
- 從 context.last_response 取得 HTTP response
- 使用 response.json() 解析回傳值
- 驗證 API 回傳值（而非資料庫狀態）

### Step 3: 生成測試基礎設施
包含必要的 Models、Repositories、Ports、Fakes、Service 介面

---

## Complete Example

### Input（Step Definition 樣板）

```python
# ${STEP_DEFINITIONS_DIR}/system_commands/configure_dns.py

from behave import when


@when('系統為網站 "{website_id}" 設定 DNS')
def step_impl(context, website_id):
    """
    TODO: [事件風暴部位: System Command - ConfigureDNS]
    TODO: 參考 System-Command-Handler.md 實作
    """
    pass
```

### Output 1（Step Definition 程式碼）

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

### Output 2（Domain Service 介面）

```python
# ${SERVICES_DIR}/configure_dns_service.py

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

### Output 3（Port Interface）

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

### Output 4（Fake 實作）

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

### Output 5（更新統一 environment.py）

紅燈階段**不需要**建立新的 `environment.py`。所有 feature 共用 `${ALL_FEATURES_DIR}/environment.py`。

紅燈階段需要在統一 environment.py 的 `before_scenario()` 中新增：
1. **Repositories**：新增此 feature 需要的 Repository 到 `context.repos`
2. **Fakes**：新增此 feature 需要的 Fake 到 `context.external`
3. **Domain Services**：新增此 feature 的 Service 到 `context.services`（注入 Repos + Fakes + EventCollector）
4. **API Client（若尚未存在）**：初始化 `context.api_client = TestClient(app)`、`context.jwt_helper = JwtHelper()`、`context.last_response = None`（用於透過既有 API 端點進行驗證）

**重要**：System-Actor 豐富的是**既有 API 端點**的功能（由 User-Actor 建立）。`api_client` 和 `jwt_helper` 用於在 Then 步驟中透過這些既有端點驗證 Domain Service 的執行結果，不用於建立新的 API 端點。

**helpers 放在 `${HELPERS_DIR}/`**（統一目錄，所有 feature 共用），environment.py 透過 `from helpers.xxx import Xxx` 匯入。

### 預期結果：所有 Scenario 都失敗（紅燈）

**重要**：紅燈階段**所有 Scenario 都必須失敗**，包括失敗路徑的 Scenario。不允許任何 Scenario 意外通過。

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

**為什麼失敗路徑的 Scenario 也必須失敗？**
- `NotImplementedError` 不是業務錯誤，不應被 `except Exception` 捕獲
- 若被捕獲，`context.last_error` 會被設定，導致 `Then 操作失敗` 意外通過（假綠燈）
- `NotImplementedError` 必須轉為 `AssertionError`，確保 Behave 顯示 **Failed**（非 **Error**）
- 紅燈原則：在 Service 未實作前，**沒有任何 Scenario 應該通過**

**這就是紅燈**：
- ✅ Step Definition 程式碼完整且正確
- ✅ SQLAlchemy Model 定義完整
- ✅ Repository 定義完整並使用真實資料庫
- ✅ Port Interface 定義完整
- ✅ Fake 實作定義完整
- ✅ Domain Service 介面已定義（但 `raise NotImplementedError`）
- ✅ **所有 Scenario 都 Failed**（Behave 顯示 Failed，非 Error，不存在意外通過）

---

### 步驟 7: 移除該 Feature File 最上方的 `@ignore` tag

當你完成這個 feature 的紅燈實作後，請把該 feature file 第一行的 `@ignore` 刪掉，讓它後續可以被「排除 `@ignore` 的回歸測試」涵蓋到。

**移除時機**：
- 完成所有 Step Definitions 的實作
- 完成所有必要的 Models、Repositories、Ports、Fakes
- 確認測試執行後達到預期的紅燈狀態（NotImplementedError）

**移除後驗證**：
```bash
# 執行該 feature 的測試，確認達到紅燈狀態
behave ${FEATURE_DIR}/configure-dns.feature

# 執行所有未標記 @ignore 的測試（回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

---

## Critical Rules

### R1: Step Definition 程式碼必須完整
測試邏輯必須完整實作，不能有 `pass` 或空白。

```python
# ✅ 正確：完整的測試邏輯（排除 NotImplementedError）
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

### R2: 所有依賴從 context 取得
必須從 context 取得所有依賴，不使用 fixture 參數。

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

### R3: SQLAlchemy Model 必須完整定義且放在 app/ 中
Model 定義必須包含所有欄位、型別、主鍵，並放在 `app/models/` 中。

### R4: Repository 必須使用 SQLAlchemy 且放在 app/ 中
Repository 內部必須使用 SQLAlchemy 操作真實資料庫，並放在 `app/repositories/` 中。

### R5: Domain Service 只定義介面
紅燈階段 Domain Service 的 execute() 方法只有 `raise NotImplementedError`。

### R6: 所有測試都會 Failed（紅燈）
紅燈階段**所有 Scenario** 都必須 Failed（NotImplementedError → AssertionError），Behave 顯示 Failed 而非 Error，不允許任何 Scenario 意外通過。

### R7: 使用 Testcontainers 啟動真實資料庫
environment.py 必須使用 Testcontainers 啟動 PostgreSQL。

### R8: Context 用於跨步驟傳遞資料
使用 context 在 Given/When/Then 之間傳遞資料。

```python
# ✅ 正確：使用 context 傳遞資料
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

### R9: Port Interface 必須定義在 app/ports/ 中
外部服務的介面定義放在 `app/ports/`，Fake 實作放在 `${HELPERS_DIR}/`。

### R10: EventCollector 必須正確初始化
environment.py 中必須初始化 InMemoryEventCollector，並透過 `context.domain_events` 提供事件引用。

---

## 與 Unit Test 紅燈的比較

| 面向 | Unit Test 紅燈 | System-Actor E2E 紅燈 |
|------|---------------|----------------------|
| 測試對象 | Service 方法 | Domain Service 方法（豐富既有 API 功能） |
| 資料庫 | FakeRepository（記憶體） | PostgreSQL (Testcontainers) |
| 外部服務 | Fake | Fake |
| 失敗原因 | NotImplementedError | NotImplementedError |
| 需要定義 | Entity, Repository, Service 介面 | SQLAlchemy Model, Repository, Port, Service 介面, Fakes |
| Models 位置 | `app/models/` | `app/models/` |
| Repositories 位置 | `app/repositories/` | `app/repositories/` |
| Services 位置 | `app/services/` | `${SERVICES_DIR}/` |
| 測試框架 | Behave + context.repos/services | Behave + context.services/db_session + api_client/jwt_helper |
| 既有 API 驗證 | — | 可透過 context.api_client 查詢既有端點（api.yml） |
| 不需要定義 | 業務邏輯 | Domain Service 業務邏輯、API 端點（已由 User-Actor 建立） |

**關鍵共同點**：
- ✅ Models、Repositories、Ports **都放在 `app/` 中**（生產環境需要）
- ✅ 測試只是使用這些組件，不擁有它們

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
