# Result-Handler（前端 Then 步驟 — 操作結果驗證）

## 觸發條件

Then 語句中驗證操作的結果回饋，包含：
- Toast 通知（`應顯示提示 "..."`）
- 錯誤訊息（`應顯示錯誤 "..."`）
- 頁面跳轉（`用戶應被導向「...」頁面`）
- 外部重新導向（`用戶應被導向外部{page} "{url}"`）

## 任務

驗證用戶操作後的結果回饋——成功提示、錯誤訊息、或頁面跳轉。

**與其他 Then Handler 的差異**：
- **Visual-Then-Handler**：驗證靜態可見內容（文字、元素、列表）
- **State-Then-Handler**：驗證非視覺狀態（URL、storage）
- **Result-Handler**：驗證操作後的動態回饋（toast、error、redirect）

**重要**：
- 每個 Then 步驟開頭必須呼叫 `world.ensureNavigated()`，觸發 deferred navigation。
- 這些步驟在 Mock 模式和 Real 模式下行為完全一致（驗證 UI，不涉及 API 設定）。

---

## Deferred Navigation

Given 步驟只設定 `world.targetPath`，不立即導航。
Then 步驟（如果是場景中第一個觸發的步驟）也會觸發導航。

---

## 識別規則

| 句型 | 子類型 | 說明 |
|------|--------|------|
| `應顯示提示 "{message}"` | Toast (Success) | 驗證成功 toast 通知 |
| `應顯示錯誤 "{message}"` | Error | 驗證錯誤訊息 |
| `用戶應被導向「{page}」頁面` | Redirect | 驗證頁面跳轉 |
| `用戶應被導向外部{page} "{url}"` | External Redirect | 驗證外部重新導向 |

---

## Toast vs Error 的區別

| 面向 | Toast（成功提示） | Error（錯誤訊息） |
|------|-----------------|-----------------|
| 句型 | `應顯示提示 "..."` | `應顯示錯誤 "..."` |
| 常見 UI | Toast notification | Toast / inline error / alert |
| 語境 | 操作成功後 | 操作失敗後 |
| ARIA role | `role="status"` 或 `role="alert"` | `role="alert"` |

---

## ARIA Role 策略

- Toast / Error 使用 ARIA role 定位（`role="alert"` / `role="status"`），優先於 CSS selector。
- 頁面跳轉使用 URL 斷言驗證。

---

## Redirect 驗證注意事項

### 等待導航完成

頁面跳轉可能需要時間，使用具有 auto-waiting 的斷言驗證 URL，會自動重試直到 URL 匹配。

### 動態 ID 的路徑

跳轉到詳情頁時，URL 可能包含動態 ID（如 `/websites/abc-123`），使用 regex 映射避免硬編碼 ID。

---

## Critical Rules

### R1: 每個 Then 步驟必須呼叫 `world.ensureNavigated()`
確保 deferred navigation 在驗證前完成。

### R2: 使用 Playwright `expect` 斷言
所有驗證必須使用 `expect` API，利用其 auto-waiting 和 retry 機制。

### R3: Toast/Error 使用 ARIA role 定位
優先使用 `role="alert"` 或 `role="status"` 定位通知元素，避免 CSS selector。

### R4: Redirect 路由對齊 `sitemap.yml`
頁面名稱到 URL 的映射必須與 sitemap.yml 一致。

### R5: 不在 Result-Handler 中驗證靜態內容
頁面靜態內容（文字、列表）使用 Visual-Then-Handler 驗證。

### R6: Import 來自 `base.fixture.ts`
所有 Step Definition 從 `base.fixture` import `Then`，從 `@playwright/test` import `expect`。

### R7: 一個 Step Pattern 對應一個 .ts 檔
遵循 Step Definition 的檔案組織規範，每個 pattern 獨立一個檔案。

---

## Code Patterns

See `tech-stacks/${TECH_STACK}/handlers/result.patterns.md` for TypeScript/Playwright implementation patterns.
