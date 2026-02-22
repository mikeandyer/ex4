---
name: frontend-behavior-discovery
description: Transform Frontend Event Storming into Gherkin Feature Files for browser-based E2E testing with Playwright. Each Feature represents a User Journey.
args:
  # 完整路徑變數見 prompts/config.toml ([shared] + [frontend-actor])
  # FEATURE_DIR = ${FRONTEND_FEATURES_DIR}/${DOMAIN}，例如 specs/features/frontend/dashboard
  DOMAIN: <由使用者提供>
input: User idea (raw text) | ${ES_SPEC_PATH} (Frontend Event Storming spec)
output: ${FEATURE_SPECS_DIR}/${DOMAIN}/*.feature
---

# 前端行為探索

---

## 執行流程

### 功能識別

1. 判斷輸入來源：
   - **若來自 `${ES_SPEC_PATH}`**：讀取 ES 中的 User Interactions 與 Page Views，按 User Journey 分組。每個 Journey 對應一個 Feature file。ES 中已記載的 Rules 作為澄清的起點，僅對 `(待澄清)` 欄位進行澄清。
   - **若來自 User idea**：解析 idea，識別 User Journey（用戶完成某個目標的完整路徑）。
2. 將識別結果列表呈現給用戶確認，說明會開出幾個 Feature。
3. 確認後，進入草稿模式或澄清模式。

### 草稿模式（ES 項目已 clear）

**當 ES 項目無 `(待澄清)` 標記時，AI 直接根據 ES 的 Rules 生成完整的 Feature File 草稿，不逐條提問。**

- ES 中的每條原子規則 → 對應一條 Gherkin Rule + Example。
- AI 自行推斷具體的測試資料（例如用戶名 `Alice`、網站名 `My Blog`）。
- 草稿產出後由協調器統一展示，用戶審閱確認或糾正。

### 澄清模式（逐一功能處理）

針對含 `(待澄清)` 的功能或 raw idea 輸入，按以下固定順序澄清其規則：

1. **前置（頁面狀態）** — 互動前頁面必須處於什麼狀態？
2. **前置（輸入驗證）** — 客戶端輸入有什麼約束？
3. **後置（視覺回饋）** — 互動後用戶看到什麼？
4. **後置（導航/狀態）** — 互動後頁面導航或狀態如何變化？

每條規則依照協調器定義的澄清循環進行：提問 → 更新 → 確認 → 下一題。

一個功能的所有規則皆為 clear 後，進入下一個功能。

---

## Feature File 格式

**關鍵字一律使用英文：Feature / Rule / Example / Given / When / Then / And / But。檔案開頭不標註語言。**

**本關注點產出的所有 Feature File 必須在最上方標註 `@ignore` 標籤。**

```gherkin
@ignore
Feature: <User Journey 名>

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「<頁面名>」頁面

  # ========== 前置條件 ==========

  Rule: 前置（頁面狀態）- <主詞>必須<單一條件>

    Example: <情境描述>
      Given <前置條件>
      When <用戶操作>
      Then <預期結果>

  Rule: 前置（輸入驗證）- <主詞>必須<單一條件>

    Example: <情境描述>
      Given <前置條件>
      When <帶有不合法輸入的操作>
      Then 應顯示錯誤 "<錯誤訊息>"

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- <主詞>應<單一條件>

    Example: <情境描述>
      Given <前置條件>
      When <用戶操作>
      Then <視覺回饋驗證>

  Rule: 後置（導航/狀態）- <主詞>應<單一條件>

    Example: <情境描述>
      Given <前置條件>
      When <用戶操作>
      Then <導航/狀態驗證>
```

---

## Rule 命名與原子化

### 命名句型

每條 Rule 的名稱必須遵循：

```
Rule: <類型前綴> - <主詞> 必須/應 <單一條件>
```

- **類型前綴**：`前置（頁面狀態）`、`前置（輸入驗證）`、`後置（視覺回饋）`、`後置（導航/狀態）`
- **主詞**：一個明確的 UI 元素、表單欄位、或頁面狀態（如「網站名稱」「建立按鈕」「成功提示」）
- **動詞**：前置用「必須」（約束），後置用「應」（預期結果）
- **單一條件**：一個可驗證的具體斷言（如「不為空」「顯示成功」「導向詳情頁」）

**正確：**
```
Rule: 前置（頁面狀態）- 用戶必須已登入
Rule: 前置（輸入驗證）- 網站名稱必須不為空
Rule: 後置（視覺回饋）- 成功提示應顯示「建立成功」
Rule: 後置（導航/狀態）- 用戶應被導向網站詳情頁
```

**錯誤（違反原子化）：**
```
Rule: 前置（輸入驗證）- 網站名稱必須不為空且不超過 100 字
```
→ 兩個條件，應拆為兩條 Rule。

### 原子化判定

- 陳述句中出現「且」「和」「並且」→ 拆分為多條 Rule。
- 陳述句中出現「或」→ 多選一條件，保留在同一條 Rule。

### 必要欄位規則（必備 + 允許合併）

每個包含表單的 Feature **至少**必須有一條「前置（輸入驗證）」Rule 驗證必要欄位。

所有「缺少必要欄位」的檢查可以合併為單一 Rule，使用 Scenario Outline：

```gherkin
Rule: 前置（輸入驗證）- 必要欄位必須提供

  Scenario Outline: 缺少 <缺少欄位> 時應顯示錯誤
    Given API 回傳以下產業列表：
      | name            |
      | Food & Beverage |
      | Technology      |
    When 用戶填入以下資料：
      | 網站名稱 | 產業     |
      | <名稱>   | <產業>   |
    And 用戶提交表單
    Then 應顯示錯誤 "<錯誤訊息>"

    Examples:
      | 缺少欄位 | 名稱    | 產業            | 錯誤訊息       |
      | 名稱     |         | Food & Beverage | 名稱為必填     |
      | 產業     | My Blog |                 | 請選擇產業     |
```

---

## 前端 Gherkin Step 語彙表

### Given（前置狀態設定）

| 句型 | 用途 | Handler |
|------|------|---------|
| `用戶 "{name}" 已登入` | 設定認證狀態 | Page-Setup |
| `用戶在「{page}」頁面` | 導航到指定頁面 | Page-Setup |
| `API 回傳以下{resource}：` + datatable | Mock API 成功回應 | Page-Setup |
| `API 回傳錯誤 {statusCode}` | Mock API 錯誤回應 | Page-Setup |
| `「{element}」顯示為 "{state}"` | 設定元素初始狀態 | Page-Setup |

### When（用戶操作）

| 句型 | 用途 | Handler |
|------|------|---------|
| `用戶點擊「{element}」` | 點擊按鈕/連結 | Action |
| `用戶在「{field}」輸入 "{value}"` | 填入單一欄位 | Action |
| `用戶填入以下資料：` + datatable | 填入多欄位 | Action |
| `用戶提交表單` | 提交表單 | Action |
| `用戶選擇「{option}」` | 選擇下拉選項 | Action |
| `用戶前往「{page}」頁面` | 頁面導航 | Navigation |

### Then（驗證）

| 句型 | 用途 | Handler |
|------|------|---------|
| `頁面應顯示 "{text}"` | 驗證文字可見 | Visual-Then |
| `「{element}」應可見` | 驗證元素可見 | Visual-Then |
| `「{element}」應不可見` | 驗證元素不可見 | Visual-Then |
| `頁面應顯示以下{resource}：` + datatable | 驗證列表/表格資料 | Visual-Then |
| `應顯示載入狀態` | 驗證 loading 呈現 | Visual-Then |
| `應顯示空狀態提示` | 驗證空狀態呈現 | Visual-Then |
| `「{field}」應顯示錯誤 "{message}"` | 驗證欄位錯誤 | Visual-Then |
| `「{button}」應為 "{state}"` | 驗證按鈕狀態 | Visual-Then |
| `應顯示提示 "{message}"` | 驗證 toast 通知 | Result |
| `應顯示錯誤 "{message}"` | 驗證錯誤訊息 | Result |
| `用戶應被導向「{page}」頁面` | 驗證頁面跳轉 | Result |
| `URL 應為 "{path}"` | 驗證 URL | State-Then |

---

## 資料驅動原則

每個 Step 必須指定具體、可驗證的資料，禁止模糊描述。

**錯誤示範：**
```gherkin
Given 用戶在建立網站頁面
When 用戶填寫表單
Then 網站建立成功
```

**正確示範：**
```gherkin
Given 用戶 "Alice" 已登入
And 用戶在「建立網站」頁面
And API 回傳以下產業列表：
  | name            |
  | Food & Beverage |
  | Technology      |
When 用戶填入以下資料：
  | 網站名稱 | 說明            | 產業            |
  | My Blog  | A cozy blog     | Food & Beverage |
And 用戶提交表單
Then 應顯示提示 "網站建立成功"
And 用戶應被導向「網站詳情」頁面
```

**規則：**
- Given：明確指定認證狀態、頁面、API mock 資料（使用 datatable）。
- When：明確指定操作的元素、輸入的值。
- Then：明確指定預期看到的文字、元素、URL。
- **禁止在 datatable 中使用 JSON 字串。**

---

## API Mock 資料原則

前端測試透過 Mock API 回應來控制測試資料，不直接操作資料庫。

### Mock 資料來源

Mock 資料的欄位與型別必須參考 `${API_SPECS_PATH}` 中定義的 response schema。

```gherkin
# ✅ 正確：欄位對齊 api.yml 的 response schema
Given API 回傳以下網站：
  | id    | name    | status       | industry        |
  | web-1 | My Blog | PROVISIONING | Food & Beverage |

# ❌ 錯誤：欄位與 api.yml 不一致
Given API 回傳以下網站：
  | website_id | title   | state |
  | web-1      | My Blog | new   |
```

### 錯誤回應 Mock

```gherkin
Given API 回傳錯誤 500
```

或更具體：

```gherkin
Given API 「建立網站」回傳錯誤 400，訊息為 "name_required"
```

---

## Feature File 邊界：User Journey

**1 個 Feature = 1 個 User Journey（用戶完成某個目標的完整路徑）。**

一個 Journey 可能涵蓋：
- 多個 User Interactions（填表、點擊、選擇）
- 多個 API Calls（載入資料、提交、查詢結果）
- 跨頁面導航（從列表頁到建立頁到詳情頁）

**分組原則**：
- 以用戶目標為導向：「我想建立一個網站」→ `create-website.feature`
- 以查看資訊為導向：「我想看我的網站列表」→ `list-websites.feature`
- 以管理操作為導向：「我想刪除一個網站」→ `delete-website.feature`

**命名慣例**：`<動作>-<resource>.feature`（kebab-case）

---

## Key 識別規則

### Key 選擇原則

- **用戶**：使用 name（如 `"Alice"`）
- **頁面**：使用中文頁面名（如 `「建立網站」`）
- **表單欄位**：使用中文欄位名（如 `「網站名稱」`）
- **按鈕/連結**：使用按鈕上的文字（如 `「提交」`、`「建立網站」`）

### 引號規則

- **「」書名號**：UI 元素名稱（頁面、按鈕、欄位）— `用戶在「建立網站」頁面`
- **""雙引號**：資料值（用戶名、輸入值、訊息）— `用戶 "Alice" 已登入`

此規則區分「UI 元素的名稱」與「資料的值」，提升可讀性。

---

## 核心約束

**嚴格遵守用戶提供的資訊，不添加、不假設、不推測任何未明確說明的內容。**

**Mock 資料欄位必須對齊 `${API_SPECS_PATH}` 的 response schema。**

**Feature File 的所有描述性內容必須使用繁體中文撰寫。** 包含：Rule 名稱、Example 名稱、Given / When / Then 步驟的自然語言描述。僅 Gherkin 關鍵字（Feature / Rule / Example / Given / When / Then / And / But / Scenario Outline / Examples）及技術性資料值（如 URL path、API status code、欄位英文名稱）維持英文。

---

## 完成條件

當所有功能的所有規則皆為 clear 狀態，輸出所有完成的 Feature File，告知用戶行為探索已完成。
