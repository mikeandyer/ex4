# State-Then-Handler（前端 Then 步驟 — 狀態驗證）

## 觸發條件

Then 語句中驗證頁面的非視覺狀態，包含：
- URL 路徑（`URL 應為 "..."`）

## 任務

驗證頁面的狀態（URL、localStorage 等非視覺層面）。

**與 Visual-Then-Handler 的差異**：
- **Visual-Then-Handler**：驗證用戶肉眼可見的內容（文字、元素、列表）
- **State-Then-Handler**：驗證頁面的非視覺狀態（URL、storage、application state）

**重要**：
- 每個 Then 步驟開頭必須呼叫 `world.ensureNavigated()`，觸發 deferred navigation。
- 這些步驟在 Mock 模式和 Real 模式下行為完全一致（驗證頁面狀態，不涉及 API 設定）。

---

## Deferred Navigation

Given 步驟只設定 `world.targetPath`，不立即導航。
Then 步驟（如果是場景中第一個觸發的步驟）也會觸發導航。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `URL 應為 "{path}"` | URL | 驗證當前 URL 路徑 |

---

## 動態參數處理

若 URL 包含動態 ID（如 `:id`），需將其轉為 regex pattern 進行匹配，避免硬編碼具體 ID 值。

---

## Critical Rules

### R1: 每個 Then 步驟必須呼叫 `world.ensureNavigated()`
確保 deferred navigation 在驗證前完成。

### R2: 使用具有 auto-waiting 的斷言
URL 驗證使用帶有 auto-waiting 機制的斷言，而非直接取 URL 比較。

### R3: URL 路徑對齊 `sitemap.yml`
驗證的 URL 路徑必須與 sitemap.yml 中定義的路由一致。

### R4: 不在 State-Then 中驗證視覺內容
可見文字/元素驗證使用 Visual-Then-Handler。

### R5: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `Then`，從 `@playwright/test` import `expect`。

### R6: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/state-then.patterns.md` for TypeScript/Playwright implementation patterns.
