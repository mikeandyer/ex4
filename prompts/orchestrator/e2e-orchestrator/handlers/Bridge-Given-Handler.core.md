# Bridge-Given-Handler (Orchestrator E2E Version)

## Trigger
Given 語句描述 Orchestrator 測試中的**前置狀態設定**

**本 Handler 涵蓋三類 Pattern**：

| Pattern | 識別規則 | 範例 |
|---------|---------|------|
| **A: Bridge Given（資源級 Fake 狀態）** | 「已建立的」+ 資源名稱 + 狀態設定 | `已建立的網站 "..." 的子網域已有 DNS 記錄` |
| **B: Prerequisite Given（推進部署階段）** | 「已建立的」+ 資源名稱 + 「已完成」+ 步驟 | `已建立的網站 "..." 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE` |
| **C: Global State Given（全域 Fake 狀態）** | 不含「已建立的」，描述全域服務狀態 | `共享 MySQL 狀態為 "unavailable"` |

## 與 System-Actor Aggregate-Given-Handler 的差異

| 面向 | System-Actor Aggregate-Given | Pattern A (Bridge Given) | Pattern B (Prerequisite) | Pattern C (Global State) |
|------|------------------------------|-------------------------|--------------------------|--------------------------|
| ID 來源 | Gherkin 帶 ID（`"WEB-001"`） | `context.ids[name]` | `context.ids[name]` | **無（不需要 ID）** |
| 呼叫對象 | Repository / external | external（Fake） | **services（多個）** | external（Fake） |
| 範圍 | 特定資源 | 特定資源 | 特定資源 | **全域** |
| 用途 | DB 資料建立 / Fake 狀態 | 失敗場景條件 | **推進部署階段** | **全域基礎設施故障** |

---

## Pattern A: Bridge Given（資源級 Fake 狀態設定）

### 識別規則
- 語句中包含「已建立的」+ 資源名稱
- 描述外部服務或系統狀態的設定
- 出現在 When 之前（失敗場景的前置條件）

### 實作流程

1. **從 context.ids 查找動態 ID**
2. **若找不到 ID，raise ValueError**
3. **查看既有的 System-Actor Given Step**，了解它呼叫哪個 Fake 方法
4. **（可選）從 DB 查詢相關屬性**（如 subdomain）
5. **呼叫同一個 Fake 方法**

### 核心原則：參考既有 System-Actor Given Step（Copy-Don't-Guess）

Bridge-Given 的實作**不應猜測 Fake API**。正確做法是：

1. 找到功能相同的既有 System-Actor Given Step（用 ID 的版本）
2. 看它呼叫了哪個 external 的什麼方法
3. 在 Bridge 版本中呼叫同一個方法，只是把 ID 來源改為 context.ids[name] 查找

```
既有 System-Actor Step                    Bridge Step（你要寫的）
─────────────────────                    ──────────────────────
@given('網站 "{website_id}" 的X為 "Y"')  @given('已建立的網站 "{name}" 的X為 "Y"')
def step_impl(context, website_id):      def step_impl(context, name):
                                             website_id = context.ids.get(name)
    context.external.xxx.method(...)         context.external.xxx.method(...)
                                             ↑ 同一個 Fake 方法呼叫
```

### 何時需要 DB 查詢？

- 既有 Step 直接用 `website_id` 呼叫 Fake → Bridge 版本不需要額外 DB 查詢
- 既有 Step 先查 DB 取 `subdomain` 再呼叫 Fake → Bridge 版本也需要查 DB

---

## Pattern B: Prerequisite Given（推進部署階段）

### 識別規則
- 語句中包含「已建立的」+ 資源名稱 + 「已完成」+ 步驟名稱
- 出現在 Background 中，Setup Given 之後
- 目的：將資源狀態推進到特定部署階段，讓子管線測試從正確的起點開始

### 為什麼需要？

子管線的隔離測試需要從特定部署階段開始。例如：
- **InstallWordPressPipeline** 測試需要網站已完成 `PROVISION_INFRASTRUCTURE`
- **ConfigureDNSPipeline** 測試需要網站已完成 `CONFIGURE_WORDPRESS`

```gherkin
Background:
  Given user "Alice" authenticates successfully
  And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"      ← Setup Given
  And 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE  ← Prerequisite Given
```

### 實作流程

1. **從 context.ids 查找動態 ID**
2. **根據目標步驟，依序呼叫 Domain Services** 推進狀態
3. **不儲存結果到 last_result**（這是 Given，不是 When）

**注意**：某些 Services 可能需要額外參數（如 `provision_infrastructure` 需要 cpu, memory 等）。
實作時需查看各 Service 的 `execute()` 簽名，提供合理的預設值。

---

## Pattern C: Global State Given（全域 Fake 狀態設定）

### 識別規則
- 語句**不包含**「已建立的」或任何資源名稱
- 描述全域基礎設施或外部服務的可用性狀態
- 常見句型（非窮舉）：
  - 「共享 MySQL 狀態為 "unavailable"」
  - 「Docker Engine 狀態為 "unavailable"」
  - 「Cloudflare API 狀態為 "auth_failed"」
  - 「Cloudflare Tunnel 狀態為 "unavailable"」
  - 「共享 Nginx 狀態為 "unavailable"」
  - 「WordPress 容器健康檢查狀態為 "failing"」

### 為什麼需要？

子管線的失敗場景需要模擬全域基礎設施故障。這些狀態是全域的（不屬於某個特定網站），因此 Gherkin 語句不帶資源名稱。

### 實作流程

1. **從 Gherkin 參數取得狀態值**
2. **查看對應的 Fake 類別**，找到全域狀態設定方法
3. **直接呼叫 external 的 Fake 方法**（不需 ID 查找）

---

## Critical Rules

### R1: 必須從 context.ids 查找 ID（Pattern A、B）
Pattern C 不需要。

### R2: 找不到 ID 時 raise ValueError（Pattern A、B）

### R3: 參考既有 Fake 實作（Pattern A、C）
不要猜測 Fake API。先查看對應 Fake 類別或既有 System-Actor Step 的實際方法。

### R4: 需要 DB 查詢時使用 Repository（Pattern A）

### R5: Prerequisite Given 使用 services（Pattern B）
Pattern B 是唯一在 Given 中呼叫 Services 的例外——因為它的目的是推進狀態，不是設定 Fake。

### R6: Prerequisite Given 不儲存結果（Pattern B）
Pattern B 是 Given（前置條件），不是 When（被測試的動作）。

## Code Patterns

> 技術棧相關的 Python 程式碼範例、context.external/context.services 用法，請參考 `tech-stacks/${TECH_STACK}/handlers/bridge-given.patterns.md`

---

**文件建立日期**：2025-02-15
**文件版本**：Orchestrator E2E BDD Version 2.0
