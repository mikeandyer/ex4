# Gherkin-to-Step-Definition Translator (Orchestrator E2E Behave Version)

## 專案根目錄與預設路徑

- **Feature Files**：`specs/features/orchestrator/*.feature`
- **Step Definitions**：`specs/features/steps/`
- **Behave Environment**：`specs/features/environment.py`
- **Domain Services**：`app/services/`
- **Handler Prompts（Orchestrator）**：`prompts/orchestrator/handlers/`

## Role

從 Orchestrator Feature File 生成 **Bridge Step Definition 樣板**，識別事件風暴部位，並指引使用對應的 Handler Prompt 生成程式碼。

**重要**：此 Prompt 的產出僅為「樣板」（TODO 註解），不包含實作邏輯。實作邏輯由後續的 Handler Prompts 負責。

---

## Orchestrator 與 System-Actor Step Templates 的差異

| 面向 | System-Actor Step Templates | Orchestrator Step Templates |
|------|---------------------------|---------------------------|
| When 步驟 | 直接呼叫 Domain Service（用 ID） | **Bridge：Name → ID → Orchestrator Service** |
| Given 步驟 | DB 資料建立 / Fake 狀態設定（用 ID） | **Bridge：Name → ID → Fake 狀態設定** |
| Then 步驟 | DB 查詢驗證 / Event 驗證 | **大部分重用既有步驟（API 驗證）** |
| 新增步驟比例 | 全部都是新步驟 | **少數 Bridge 步驟，大量重用** |
| Handler 參考 | System-Command / Aggregate-Given/Then | **Bridge-Command / Bridge-Given / Bridge-Query** |

---

## 工作流程

**⚠️ 重要：永遠不要覆蓋已存在的 Step Definition！**

1. **此 Prompt（樣板生成）**：
   - **第一步：掃描現有 Step Definitions**（避免覆蓋）
   - 解析 Feature File，列出所有需要的步驟
   - 對比現有步驟，找出缺少的步驟
   - 識別事件風暴部位（僅針對缺少的步驟）
   - 生成 Step Definition 骨架（behave 裝飾器、方法簽名、TODO 註解）
   - 輸出：包含 TODO 註解的樣板檔案（僅針對缺少的步驟）

2. **後續工作（Handler Prompts）**：
   - 根據標註的 Handler Prompt 實作具體邏輯
   - 替換 TODO 為實際程式碼

---

## 執行前檢查（防止覆蓋已存在的 Step Definition）

### 步驟 1：掃描現有 Step Definitions

```bash
# 列出所有現有的 Step Definition 檔案
find specs/features/steps -type f -name "*.py"

# 搜尋所有已定義的 step patterns
grep -r "@given\|@when\|@then" specs/features/steps/
```

### 步驟 2：提取已存在的 Step Patterns

從現有檔案提取所有 `@given('...')`, `@when('...')`, `@then('...')` 的 Pattern，建立「已存在步驟清單」。

### 步驟 3：對比 Feature File 需要的步驟

```
✅ 已存在的步驟（直接重用）:
- Given user "Alice" authenticates successfully     → aggregate_given/authenticate_user.py
- When user "Alice" creates a website...            → commands/create_website_with_details.py
- Then the operation succeeds                       → common_then/operation_succeeds.py
- And website "My Blog" status should be "..."      → aggregate_then/website_status.py
- And website "My Blog" should have a unique...     → aggregate_then/website_unique_subdomain.py
- Then 操作成功                                     → common_then/success.py
- When user "Alice" queries website "My Blog"       → query/query_website_by_name.py
- Then 回應中應包含：                                → readmodel_then/response_should_contain.py
- Then 日誌應包含：                                  → readmodel_then/log_should_contain.py

📝 需要新增的步驟（Bridge Steps）:
- When 系統對已建立的網站 "..." 執行部署流程...      → 需 Bridge-Command-Handler
- Given 已建立的網站 "..." 的基礎設施狀態為 "..."    → 需 Bridge-Given-Handler
- Given 已建立的網站 "..." 的資料庫狀態為 "..."      → 需 Bridge-Given-Handler
- Given 已建立的網站 "..." 的子網域已有 DNS 記錄     → 需 Bridge-Given-Handler
- When 查詢已建立的網站 "..." 的部署日誌             → 需 Bridge-Query-Handler

📝 需要新增的步驟（Setup Given — 管線隔離用）:
- Given 使用者 "..." 已建立網站，名稱 "..."，產業 "..." → Setup Given（直接建立，不透過 API）
```

---

## Decision Rules（Orchestrator 版本）

### Rule 1: Given 語句識別

#### Pattern 1.1: Bridge Given（已建立的 + 外部狀態設定）
**識別規則**：
- 語句中包含「已建立的」+ 資源名稱
- 描述外部服務或系統狀態的設定
- 出現在 Background 之後、When 之前

**Handler**：→ Bridge-Given-Handler.md

**輸出**：
```python
@given('已建立的網站 "{website_name}" 的基礎設施狀態為 "{status}"')
def step_impl(context, website_name, status):
    """
    TODO: [事件風暴部位: Bridge Given - Infrastructure State]
    TODO: 參考 Bridge-Given-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 設定 context.external.infrastructure 的 Fake 狀態
    """
    pass
```

#### Pattern 1.2: Setup Given（管線隔離用 — 直接建立資源）
**識別規則**：
- 語句描述「使用者 "..." 已建立」某資源
- 用於管線隔離測試的 Background，**直接透過 Service 建立資源，不透過 API**
- 目的：避免觸發 API 層的自動部署，讓隔離測試能在建立後、部署前設定 Fake 狀態

**處理**：直接實作（不需專用 Handler，邏輯簡單明確）

**輸出**：
```python
@given('使用者 "{user_name}" 已建立網站，名稱 "{name}"，產業 "{industry}"')
def step_impl(context, user_name, name, industry):
    """
    TODO: [事件風暴部位: Setup Given - Direct Website Creation]
    TODO: 取得 user_id（從 context.ids[user_name] 或 context 認證資訊）
    TODO: 直接呼叫 WebsiteService.create_website()（不透過 API，不觸發自動部署）
    TODO: 將 website.id 存入 context.ids[name]
    """
    pass
```

#### Pattern 1.3: 既有 Given（不含「已建立的」）
**識別規則**：
- 標準 Given 語句（如 `Given user "Alice" authenticates successfully`）

**處理**：直接重用，不生成樣板

### Rule 2: When 語句識別

#### Pattern 2.1: Bridge Command（系統對已建立的 + 編排操作）
**識別規則**：
- 語句中包含「系統對已建立的」
- 描述的是 Orchestrator 的編排流程

**Handler**：→ Bridge-Command-Handler.md

**輸出**：
```python
@when('系統對已建立的網站 "{website_name}" 執行部署流程，CPU {cpu:d} 核、記憶體 "{memory}"、儲存 "{storage}"，類型 "{infra_type}"')
def step_impl(context, website_name, cpu, memory, storage, infra_type):
    """
    TODO: [事件風暴部位: Orchestrator Command - DeploymentPipeline]
    TODO: 參考 Bridge-Command-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 呼叫 context.services.deployment_pipeline.execute()
    """
    pass
```

#### Pattern 2.2: Bridge Query（查詢已建立的 + API 查詢）
**識別規則**：
- 語句中包含「已建立的」+ 查詢動作
- 描述的是 HTTP API 查詢操作

**Handler**：→ Bridge-Query-Handler.md

**輸出**：
```python
@when('查詢已建立的網站 "{website_name}" 的部署日誌')
def step_impl(context, website_name):
    """
    TODO: [事件風暴部位: Bridge Query - GetWebsiteDeploymentLogs]
    TODO: 參考 Bridge-Query-Handler.md 實作
    TODO: 從 context.ids[website_name] 查找動態 ID
    TODO: 呼叫 context.api_client.get() 查詢 API
    """
    pass
```

#### Pattern 2.3: 既有 When（User-Actor API 操作）
**識別規則**：
- 標準 User-Actor 語句（如 `When user "Alice" queries website "My Blog"`）

**處理**：直接重用，不生成樣板

### Rule 3: Then 語句識別

**Orchestrator 的 Then 步驟幾乎都是重用既有的**：

| Then 步驟 | 重用來源 | 備註 |
|----------|---------|------|
| `Then the operation succeeds` | common_then/operation_succeeds.py | User-Actor |
| `Then 操作成功` | common_then/success.py | System-Actor |
| `Then 回應中應包含：` | readmodel_then/response_should_contain.py | System-Actor |
| `Then 日誌應包含：` | readmodel_then/log_should_contain.py | System-Actor |

**如果發現 Then 步驟不存在**，才需要新增（但這在 Orchestrator 中很少見）。

---

## Decision Tree

```
讀取 Gherkin 語句
↓
判斷位置（Given/When/Then/And）

Given:
  包含「已建立的」+ 狀態設定？
    → Bridge-Given-Handler.md（Name → ID → Fake 狀態）
  包含「使用者 "..." 已建立」+ 資源建立？
    → Setup Given（直接呼叫 Service 建立，不透過 API）
  其他 Given？
    → 檢查是否已存在，重用

When:
  包含「系統對已建立的」+ 編排操作？
    → Bridge-Command-Handler.md（Name → ID → Orchestrator Service）
  包含「已建立的」+ 查詢操作？
    → Bridge-Query-Handler.md（Name → ID → API 查詢）
  其他 When（User-Actor API）？
    → 檢查是否已存在，重用

Then:
  → 幾乎都是重用既有步驟
  → 只有在確認不存在時才生成新樣板

And:
  繼承前一個 Given/When/Then 的判斷邏輯
```

---

## Handler Prompt 映射表（Orchestrator 版本）

| 事件風暴部位 | 位置 | 識別規則 | Handler Prompt |
|------------|------|---------|---------------|
| Bridge Given | Given | 「已建立的」+ 狀態設定 | Bridge-Given-Handler.md |
| Setup Given | Given | 「使用者」+ 已建立 + 資源 | （直接實作，不需專用 Handler） |
| Orchestrator Command | When | 「系統對已建立的」+ 編排操作 | Bridge-Command-Handler.md |
| Bridge Query | When | 「已建立的」+ API 查詢 | Bridge-Query-Handler.md |
| 操作成功/失敗 | Then | 重用既有 | （不需要新 Handler） |
| API 回應驗證 | Then | 重用既有 | （不需要新 Handler） |

---

## Output 範例

### 新增的 Bridge Step 檔案結構

```
specs/features/steps/
├── orchestrator_commands/           # Bridge Command Steps
│   └── deployment_pipeline.py       # @when('系統對已建立的網站 "..." 執行部署流程...')
├── orchestrator_given/              # Bridge Given + Setup Given Steps
│   ├── setup_website.py             # @given('使用者 "..." 已建立網站，名稱 "..."，產業 "..."')
│   ├── infrastructure_status.py     # @given('已建立的網站 "..." 的基礎設施狀態為 "..."')
│   ├── database_status.py           # @given('已建立的網站 "..." 的資料庫狀態為 "..."')
│   └── dns_record_conflict.py       # @given('已建立的網站 "..." 的子網域已有 DNS 記錄')
└── orchestrator_query/              # Bridge Query Steps
    └── query_deployment_logs.py     # @when('查詢已建立的網站 "..." 的部署日誌')
```

### 更新 `__init__.py`

```python
# Orchestrator Commands (Bridge)
from .orchestrator_commands import deployment_pipeline

# Orchestrator Given (Setup + Bridge)
from .orchestrator_given import setup_website
from .orchestrator_given import infrastructure_status
from .orchestrator_given import database_status
from .orchestrator_given import dns_record_conflict

# Orchestrator Query (Bridge)
from .orchestrator_query import query_deployment_logs
```

---

## Critical Rules

### R1: 永遠不覆蓋已存在的 Step Definition
Orchestrator 重用大量既有步驟。只生成真正缺少的 Bridge Steps。

### R2: 先檢查，後生成
必須先掃描 `specs/features/steps/` 確認不存在，才生成新步驟。

### R3: Bridge 步驟使用 context.ids
所有新增的 Bridge 步驟都必須使用 `context.ids[name]` 查找動態 ID。

### R4: 標註正確的 Handler Prompt
每個樣板的 TODO 註解必須指向正確的 Orchestrator Handler（Bridge-Command / Bridge-Given / Bridge-Query）。

### R5: 使用 Behave 原生語法
使用 `from behave import given, when, then`，不使用 `parsers.parse()`。

### R6: 一個 step 一個 module
每個 Step Pattern 對應一個獨立 `.py` 檔。

### R7: 函數簽名規則
第一個參數必須是 `context`，後接 pattern 解析的參數。不包含 fixture 參數。

### R8: 註冊新 Step Definition 到 `__init__.py`
每個新建的 Bridge Step 檔案必須在 `specs/features/steps/__init__.py` 中註冊。
加入對應的 import 區塊（Orchestrator Commands / Orchestrator Given / Orchestrator Query）。

### R9: 目錄初始化
新建的目錄（`orchestrator_commands/`、`orchestrator_given/`、`orchestrator_query/`）需要建立 `__init__.py`。

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
