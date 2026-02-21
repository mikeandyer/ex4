# Navigation-Handler（前端 When 步驟 — 頁面導航）

## 觸發條件

When 語句中用戶導航到其他頁面：
- `用戶前往「{page}」頁面`

## 任務

導航到指定頁面，路由映射來自 `sitemap.yml`。

**與 Page-Setup-Handler（Given）的差異**：
- **Page-Setup-Handler (Given)**：設定 `world.targetPath`（deferred navigation），不立即導航
- **Navigation-Handler (When)**：先呼叫 `world.ensureNavigated()` 完成 deferred navigation，再導航到新頁面

**重要**：
- Navigation-Handler 是 When 步驟，**開頭必須呼叫 `world.ensureNavigated()`**。
- 這些步驟在 Mock 模式和 Real 模式下行為完全一致（純 UI 操作）。

---

## Deferred Navigation

Given 步驟只設定 `world.targetPath`，不立即導航。
When 步驟是第一個觸發實際導航的時機。

---

## 識別規則

| 句型 | 說明 |
|------|------|
| `用戶前往「{page}」頁面` | 導航到指定頁面 |

---

## 路由對照表

從 `sitemap.yml` 中提取，保持一致。路徑中的動態參數（如 `:id`）從 `world` 中取得，不硬編碼。

---

## 與 Page-Setup-Handler 的差異

| 面向 | Page-Setup-Handler (Given) | Navigation-Handler (When) |
|------|---------------------------|--------------------------|
| Gherkin 位置 | Given | When |
| 目的 | 設定初始頁面狀態 | 模擬用戶導航操作 |
| 導航方式 | Deferred（設定 `world.targetPath`） | 立即導航 |
| 時機 | 測試開始前（Background） | 測試過程中 |
| 範例 | `Given 用戶在「網站列表」頁面` | `When 用戶前往「建立網站」頁面` |

---

## Critical Rules

### R1: 每個 When 步驟必須呼叫 `world.ensureNavigated()`
確保 deferred navigation 在操作前完成。

### R2: 路由必須對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R3: 導航後等待頁面穩定
導航後使用適當等待策略確保頁面穩定。

### R4: 不在 Navigation Handler 中驗證結果
導航後的頁面內容驗證由 Then 步驟處理。

### R5: 動態參數從 world 取得
路徑中的動態參數（如 `:id`）從 `world` 中取得，不硬編碼。

### R6: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `When`。

### R7: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/navigation.patterns.md` for TypeScript/Playwright implementation patterns.
