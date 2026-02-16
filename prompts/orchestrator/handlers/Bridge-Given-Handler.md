# Bridge-Given-Handler (Orchestrator E2E Behave Version)

## Trigger
Given 語句描述**「已建立的」資源的外部服務狀態設定**

**識別規則**：
- 語句中包含「已建立的」+ 資源名稱（而非 ID）
- 描述的是外部服務狀態或模擬條件的設定
- 常見句型（非窮舉）：
  - 「已建立的網站 "..." 的基礎設施狀態為 "..."」
  - 「已建立的網站 "..." 的資料庫狀態為 "..."」
  - 「已建立的網站 "..." 的子網域已有 DNS 記錄」

**通用判斷**：如果 Given 是在 Background 建立資源之後、Orchestrator 執行之前，需要設定 Fake 狀態（用於失敗場景），且使用資源名稱（非 ID），就使用此 Handler

## 與 Aggregate-Given-Handler 的差異

| 面向 | Aggregate-Given-Handler | Bridge-Given-Handler |
|------|------------------------|---------------------|
| ID 來源 | Gherkin 參數直接帶 ID（如 "WEB-001"） | **context.ids[name] 查找動態 ID** |
| 前置條件 | 無（自行建立 Aggregate） | **Background 已透過 API 建立資源** |
| 典型用途 | 建立 DB 測試資料 | **設定 Fake 狀態（失敗場景條件）** |
| 可能需要 | 直接操作 DB | **DB 查詢取得相關屬性（如 subdomain）** |

## Task
從 context.ids 查找動態 ID → 設定 Fake 狀態（可能需要先從 DB 查詢相關屬性）

---

## 實作流程

### 步驟

1. **從 Gherkin 參數取得資源名稱**（如 `website_name = "My Blog"`）
2. **從 context.ids 查找動態 ID**（如 `website_id = context.ids["My Blog"]`）
3. **若找不到 ID，raise ValueError**
4. **查看既有的 System-Actor Given Step**（同功能、用 ID 的版本），了解它呼叫哪個 Fake 方法
5. **（可選）從 DB 查詢相關屬性**（如 Fake 方法需要 subdomain 而非 website_id）
6. **呼叫同一個 Fake 方法**，只是 ID 來源從 Gherkin 參數改為 context.ids 查找

---

## 核心原則：參考既有 System-Actor Given Step

Bridge-Given-Handler 的實作**不應猜測 Fake API**。正確做法是：

1. 找到功能相同的既有 System-Actor Given Step（用 ID 的版本）
2. 看它呼叫了哪個 `context.external.xxx` 的什麼方法
3. 在 Bridge 版本中呼叫同一個方法，只是把 ID 來源改為 `context.ids[name]` 查找

```
既有 System-Actor Step                    Bridge Step（你要寫的）
─────────────────────                    ──────────────────────
@given('網站 "{website_id}" 的X為 "Y"')  @given('已建立的網站 "{name}" 的X為 "Y"')
def step_impl(context, website_id):      def step_impl(context, name):
                                             website_id = context.ids.get(name)
    context.external.xxx.method(...)         context.external.xxx.method(...)
                                             ↑ 同一個 Fake 方法呼叫
```

**為什麼？** 因為 Fake API 可能會變（方法名、參數名、甚至哪個 Fake 負責什麼功能）。
既有的 System-Actor Step 已經是正確的實作，Bridge Step 只是加了一層 Name→ID 查找。

---

## Pattern：Bridge = 既有 Step + Name→ID 查找

### 通用模板

```python
from behave import given


@given('已建立的網站 "{website_name}" 的{某狀態}為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - {State Description}]"""

    # 第一步：Bridge — Name → ID 查找
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 第二步（可選）：如果 Fake 方法需要 subdomain 等衍生屬性，從 DB 查詢
    # website = context.repos.website.find_by_id(website_id)
    # subdomain = website.subdomain

    # 第三步：呼叫 Fake 方法（與既有 System-Actor Step 相同）
    # → 查看 specs/features/steps/aggregate_given/ 中同功能的 Step，
    #   複製它的 context.external.xxx 呼叫
    ...
```

### 範例：如何從既有 Step 推導

假設既有的 System-Actor Step 是：

```python
# specs/features/steps/aggregate_given/database_status.py（既有）
@given('網站 "{website_id}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_id, status):
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
```

那麼 Bridge 版本就是：

```python
# specs/features/steps/orchestrator_given/database_status.py（新增）
@given('已建立的網站 "{website_name}" 的資料庫狀態為 "{status}"')
def step_impl(context, website_name, status):
    """[事件風暴部位: Bridge Given - Database State]"""

    # Bridge: Name → ID
    website_id = context.ids.get(website_name)
    if not website_id:
        raise ValueError(f"找不到網站 '{website_name}' 的 ID")

    # 以下邏輯與既有 System-Actor Step 相同
    website = context.repos.website.find_by_id(website_id)
    if website:
        context.external.wordpress.set_db_status(website.subdomain, status)
```

---

## 何時需要 DB 查詢？

**規則**：查看既有 System-Actor Step 是否做了 DB 查詢。如果既有 Step 有查 DB（例如取 subdomain），Bridge 版本也需要。

**判斷方式**：
- 既有 Step 直接用 `website_id` 呼叫 Fake → Bridge 版本不需要額外 DB 查詢
- 既有 Step 先查 DB 取 `subdomain` 再呼叫 Fake → Bridge 版本也需要查 DB

---

## Critical Rules

### R1: 必須從 context.ids 查找 ID
與 Bridge-Command-Handler 相同。

```python
# ✅ 正確
website_id = context.ids.get(website_name)

# ❌ 錯誤
website_id = "WEB-001"
```

### R2: 找不到 ID 時 raise ValueError

```python
# ✅ 正確
if not website_id:
    raise ValueError(f"找不到網站 '{website_name}' 的 ID")
```

### R3: 參考既有 System-Actor Step 的 Fake 呼叫
不要猜測 Fake API。先找到同功能的既有 Step，複製它的 `context.external` 呼叫。

```python
# ✅ 正確：查看既有 Step 怎麼呼叫，然後複製
# （既有 Step 用 context.external.wordpress.set_db_status(subdomain, status)）
context.external.wordpress.set_db_status(website.subdomain, status)

# ❌ 錯誤：猜測 Fake API
context.external.database.set_status(website_id, status)  # 可能不存在
```

### R4: 需要 DB 查詢時使用 Repository

```python
# ✅ 正確：使用 Repository
website = context.repos.website.find_by_id(website_id)

# ❌ 錯誤：直接用 Session
website = context.db_session.query(Website).filter_by(id=website_id).first()
```

### R5: 不在 Given 中執行任何 Service 呼叫
Given 只設定狀態，不執行業務邏輯。

```python
# ✅ 正確：只設定狀態
context.external.infrastructure.set_status(website_id, "unavailable")

# ❌ 錯誤：在 Given 中呼叫 Service
context.services.provision_infrastructure.execute(website_id)
```

---

## File Organization

```
specs/features/steps/
└── orchestrator_given/              # Orchestrator Bridge Given Steps
    ├── infrastructure_status.py     # 基礎設施狀態設定
    ├── database_status.py           # 資料庫連線狀態設定
    ├── dns_record_conflict.py       # DNS 記錄衝突設定
    └── wordpress_status.py          # WordPress 狀態設定
```

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
