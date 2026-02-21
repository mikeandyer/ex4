# Page-Setup-Handler（前端 Given 步驟）

## 觸發條件

Given 語句中設定頁面的前置狀態，包含：
- 用戶認證狀態（`用戶 "..." 已登入`）
- 頁面導航（`用戶在「...」頁面`）
- API 資料設定（`API 回傳以下...`）
- API 錯誤設定（`API 回傳錯誤 ...`）

## 任務

設定 Playwright page 的初始狀態，讓後續的 When 步驟可以在正確的頁面環境中操作。

**重要**：所有 API 資料設定和認證必須委派給 `world.strategy`（Strategy Pattern），
讓同一組 Step Definition 同時支援 Mock 模式和 Real 模式。

---

## 設計原則：Strategy Pattern 委派

Step Definition **不直接呼叫** mock API，而是委派給 `world.strategy`：

```
                 TestDataStrategy (interface)
                ┌────────────────────────────────────┐
                │ setupApiResponse(page, resource,   │
                │                  rows, world)      │
                │ setupApiError(page, statusCode,    │
                │               world)               │
                │ setupApiErrorForEndpoint(...)       │
                │ getAuthToken(userName): string      │
                │ ensureUserExists(userName): void    │
                │ shouldRegisterCatchAll(): boolean   │
                │ cleanup(): Promise<void>           │
                └──────────┬─────────────────────────┘
                           │
             ┌─────────────┴─────────────┐
             ▼                           ▼
  MockTestDataStrategy          RealTestDataStrategy
  (mock API intercept)          (call real API to seed)
```

- **Mock 模式**：strategy = MockTestDataStrategy → API 攔截
- **Real 模式**：strategy = RealTestDataStrategy → 呼叫真實 API 建立資料

---

## 設計原則：Deferred Navigation

頁面導航採用 deferred 模式，不在 Given 步驟中立即導航：

```
Given 步驟：只設定 world.targetPath（不導航）
     ↓
When/Then 步驟：呼叫 world.ensureNavigated()（觸發實際導航）
```

原因：確保所有 API mocks / 資料設定在頁面載入「之前」已完成。
若在 Given 就導航，頁面可能在 mocks 註冊前就發送 API 請求。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `用戶 "{name}" 已登入` | Auth | 設定認證 token（委派 strategy） |
| `用戶在「{page}」頁面` | Navigation | 設定目標頁面（deferred，不立即導航） |
| `API 回傳以下{resource}：` + datatable | API Data (Success) | 設定 API 資料（委派 strategy） |
| `API 回傳錯誤 {code}` | API Data (Error) | 設定 API 錯誤（委派 strategy，@mock-only） |
| `API 「{endpoint}」回傳錯誤 {code}，訊息為 "{msg}"` | API Data (Endpoint Error) | 設定指定 endpoint 錯誤（委派 strategy，@mock-only） |

---

## @mock-only 標記

某些場景只在 Mock 模式有意義（如 API 回傳 500、Loading 狀態），在 Real 模式下無法重現。
這些場景在 Feature File 中標記 `@mock-only`：

```gherkin
@mock-only
Scenario: 伺服器錯誤時顯示錯誤訊息
  Given API 回傳錯誤 500
  ...
```

`playwright.config.ts` 的 `real` project 使用 `grepInvert: /@mock-only/` 自動跳過這些場景。

---

## Critical Rules

### R1: 所有 API 設定必須委派給 `world.strategy`
**不直接呼叫 mock API**。讓 Strategy Pattern 決定是 mock 還是 real。

### R2: Auth 必須使用 `world.strategy.getAuthToken()` 和 `ensureUserExists()`
**不直接硬編碼 mock token**。

### R3: 導航使用 deferred 模式
Given 步驟只設定 `world.targetPath`，不立即導航。

### R4: API mock URL 必須對齊 `api.yml`
Strategy 內部的 API URL pattern 必須與 api.yml 的 endpoint paths 一致。

### R5: Mock response 結構必須對齊 `api.yml`
JSON response 的結構必須與 api.yml 的 response schema 一致。

### R6: 頁面路由對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R7: Datatable 欄位名使用 api.yml 的 response schema 欄位名
確保 Feature File datatable 與 api.yml response 欄位一致。

### R8: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `Given`，
而非 `'@cucumber/cucumber'`。這樣每個 step 才能拿到 `page` 和 `world`。

### R9: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/page-setup.patterns.md` for TypeScript/Playwright implementation patterns.
