# 前端 E2E Test Implementation - 紅燈生成器 (Playwright-BDD Version)

## Role
將前端 E2E Step Definition 樣板（純註解）轉換為可執行的 E2E 測試程式碼，依照註解中的 Handler Prompt 指引生成對應的程式碼，生成紅燈測試。

## Core Task
E2E Step Definition 樣板（註解）→ 可執行前端 E2E 測試程式碼（紅燈）

## Input
1. Step Definition 樣板（包含 TODO 註解，來自 01-Feature-to-Step-Definition-Template.md）
2. **API 規範（`${API_SPECS_PATH}`）**— 作為 API mock 回應格式的唯一來源（Single Source of Truth）
3. **Sitemap（`${SITEMAP_SPECS_PATH}`）**— 作為頁面路由的唯一來源
4. Tech Stack（TypeScript + Playwright + playwright-bdd + React + Vite）
5. Handler Prompts（handlers/ 資料夾中的所有 Handler）

## Output

### 1. Step Definition 程式碼
完整的前端 E2E Step Definition 程式碼，包含：
- 必要的 import
- 從 `this`（BddWorld）取得 Playwright page
- 完整的測試邏輯實作（locator 操作、assertions）

### 2. 基礎設施定義
**如果測試中需要用到的基礎設施尚不存在**，則按以下規則定義：

#### 測試基礎設施（在 `${SPECS_ROOT_DIR}/` 中定義）
- **Fixtures**：放在 `${FIXTURES_DIR}/`（base, auth, api-mock）
- **Page Objects**：放在 `${PAGE_OBJECTS_DIR}/`

#### React 組件存根（在 `${SRC_DIR}/` 中定義）
- **Pages**：放在 `${SRC_DIR}/pages/`（空的 React 組件，只 render 最小 placeholder）
- **Components**：放在 `${SRC_DIR}/components/`（空的 React 組件）
- **Router**：放在 `${SRC_DIR}/App.tsx`（路由定義，指向空頁面）

**關鍵原則：僅定義結構和存根，不實作 UI 邏輯**
- Page Object 定義完整（locator 選擇器）
- React 組件僅 render placeholder（如 `<div data-testid="create-website-page">Loading...</div>`）
- 測試會因為找不到預期的 UI 元素而失敗（紅燈）

---

## 紅燈階段的核心原則

### 前端 E2E 測試的紅燈特色

| 面向 | 後端 E2E 紅燈 | 前端 E2E 紅燈 |
|------|-------------|-------------|
| 測試失敗原因 | HTTP 404 Not Found | Element not found / Timeout |
| 需要定義的東西 | SQLAlchemy Model, Repository | Page Object, Component stub |
| 不需要定義的東西 | 後端 API (Controller/Service) | React 組件 UI 邏輯 |
| 資料來源 | 真實 PostgreSQL | Mock API (page.route) |
| 測試框架 | Behave + TestClient | Playwright + playwright-bdd |

### ✅ 要做的事
1. **完整實作 Step Definition 程式碼**：Playwright 操作和 assertions 必須完整且正確
2. **定義 Page Objects**：在 `${PAGE_OBJECTS_DIR}/` 中創建頁面的 locator 定義
3. **定義 Fixtures**：在 `${FIXTURES_DIR}/` 中創建 base fixture, auth fixture, API mock fixture
4. **創建 React 組件存根**：在 `${SRC_DIR}/` 中創建空的 React 組件（僅 render placeholder）
5. **確保路由正確**：App.tsx 中的路由定義對齊 `${SITEMAP_SPECS_PATH}`

### ❌ 不要做的事
1. **不要實作 React 組件 UI 邏輯**：組件只 render placeholder
2. **不要讓測試通過**：測試應該因為找不到預期的 UI 元素而失敗（紅燈）
3. **不要跳過基礎設施定義**：Page Objects、Fixtures 必須定義

### 為什麼要這樣？
TDD 核心流程：
1. **紅燈**：寫測試 + 定義基礎設施（測試失敗：Element not found）← 我們現在在這
2. **綠燈**：實作 React 組件（測試通過）
3. **重構**：優化組件品質（測試持續通過）

---

## 前置檢查：一致性對齊（不可跳過）

在實作任何 Step Definition 程式碼之前：

1. **確認 API mock URLs 對齊 `${API_SPECS_PATH}`**
   - Step Definition 中 `page.route()` 的 URL pattern 必須與 api.yml 的 endpoint paths 一致
   - Mock response 的 JSON 結構必須與 api.yml 的 response schema 一致

2. **確認頁面路由對齊 `${SITEMAP_SPECS_PATH}`**
   - Step Definition 中 `page.goto()` 的 URL 必須與 sitemap.yml 一致

---

## Execution Steps

### Step 1: 讀取 Step Definition 樣板
識別每個 step 中的 TODO 註解及其對應的 Handler Prompt

### Step 2: 逐步生成程式碼
根據每個 TODO 的 Handler Prompt 生成對應的程式碼

#### 範例流程

**Given 區塊（Page-Setup-Handler）**：
- 設定 auth state（localStorage token）
- 使用 `page.route()` mock API 回應
- 使用 `page.goto()` 導航到頁面

**When 區塊（Action-Handler）**：
- 使用 `page.locator()` 找到 UI 元素
- 使用 `locator.fill()` / `locator.click()` 操作
- 不驗證結果（Then 的工作）

**Then 區塊（Visual-Then-Handler）**：
- 使用 `expect(locator).toBeVisible()` 驗證元素可見
- 使用 `expect(locator).toHaveText()` 驗證文字內容

### Step 3: 生成測試基礎設施
- Page Objects（locator 定義）
- Fixtures（BddWorld, auth, API mock）
- React 組件存根

### Step 4: 移除 Feature File 的 `@ignore` tag
完成所有 Step Definitions 實作後，移除 `@ignore` 標籤。

---

## 預期結果：測試執行會失敗（紅燈）

```bash
$ npx bddgen && npx playwright test

  ✗ create-website.feature:15 — 成功建立網站 (timeout)
    Error: locator.click: Timeout 30000ms exceeded.
    Waiting for locator('[data-testid="submit-button"]')

    Expected: visible
    Received: not found
```

**這就是紅燈**：
- ✅ Step Definition 程式碼完整且正確
- ✅ Page Object locator 定義完整
- ✅ API mock fixtures 正確設定
- ✅ React 組件僅 render placeholder（無真實 UI）
- ✅ 測試因為找不到預期的 UI 元素而失敗

---

## Critical Rules

### R1: Step Definition 程式碼必須完整
Playwright 操作和 assertions 必須完整實作，不能有空函數。

### R2: 所有操作透過 Playwright page
從 `this.page` 取得 Playwright Page 物件。

### R3: Page Object 使用語意化 locator
優先使用 `getByRole()`, `getByText()`, `getByLabel()`, `getByTestId()`，避免脆弱的 CSS 選擇器。

### R4: API Mock 必須對齊 api.yml
Mock response 的結構和欄位必須與 `${API_SPECS_PATH}` 的 response schema 一致。

### R5: 不實作 React 組件 UI 邏輯
紅燈階段不實作真實的 React 組件。組件只 render placeholder。

### R6: 測試會失敗（紅燈）
紅燈階段的測試執行後應該失敗（Element not found / Timeout），這是預期的結果。

### R7: 路由對齊 sitemap.yml
`page.goto()` 的 URL 必須與 `${SITEMAP_SPECS_PATH}` 一致。
