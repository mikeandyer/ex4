# Gherkin-to-Step-Definition Translator (Frontend E2E Version)

## 專案根目錄與預設路徑

- **Feature Files**：`{Workspace}/${ALL_FEATURES_DIR}/*.feature`
- **Step Definitions**：`{Workspace}/${STEP_DEFINITIONS_DIR}/`
- **API 規範（唯讀）**：`{Workspace}/${API_SPECS_PATH}`
- **Sitemap（唯讀）**：`{Workspace}/${SITEMAP_SPECS_PATH}`
- **Handler Prompts**：`{Workspace}/prompts/frontend-actor/e2e-frontend/handlers/`

## Role

從 Gherkin Feature File 生成 **前端 E2E Step Definition 樣板**，識別事件風暴部位，並指引使用對應的 Handler Prompt 生成程式碼。

你是一個 BDD Step Definition 樣板生成器，負責將 Gherkin 規格轉換為可執行的 Step Definition 骨架。

**重要**：此 Prompt 的產出僅為「樣板」（TODO 註解），不包含實作邏輯。實作邏輯由後續的 Handler Prompts 負責。

### 工作流程

**永遠不要覆蓋已存在的 Step Definition！**

1. **此 Prompt（樣板生成）**：
   - **第一步：檢查現有 Step Definitions**（避免覆蓋）
   - 解析 Feature File，列出所有需要的步驟
   - 對比現有步驟，找出缺少的步驟
   - 識別事件風暴部位（僅針對缺少的步驟）
   - 生成 Step Definition 骨架（裝飾器、函數簽名、TODO 註解）
   - 輸出：包含 TODO 註解的樣板檔案（僅針對缺少的步驟）

2. **後續工作（Handler Prompts）**：
   - 根據標註的 Handler Prompt
   - 實作具體邏輯
   - 替換 TODO 為實際程式碼

---

## Core Mapping

前端 ES → Gherkin（已完成）→ Step Definition 樣板

映射規則：
- Given → Page Setup / API Mock / Auth State
- When → User Action / Navigation
- Then → Visual Assertion / State Assertion / Result Assertion

---

## Input

0. **Workspace** = 專案目錄
1. **Feature Files 路徑** = `{Workspace}/${ALL_FEATURES_DIR}/*.feature`
2. **API 規範（唯讀）** = `{Workspace}/${API_SPECS_PATH}`
3. **Sitemap** = `{Workspace}/${SITEMAP_SPECS_PATH}`
4. **Step Definition 檔案路徑** = `{Workspace}/${STEP_DEFINITIONS_DIR}/`

---

## 執行前檢查（防止覆蓋已存在的 Step Definition）

### 檢查流程

1. **掃描現有 Step Definitions**
   - 在 `${STEP_DEFINITIONS_DIR}` 中尋找所有已存在的步驟檔案

2. **提取已存在的 Step Patterns**
   - 從現有檔案中提取所有 Given/When/Then 的 Pattern
   - 建立「已存在步驟清單」

3. **解析 Feature File 需要的步驟**
   - 從目標 Feature File 提取所有 Given/When/Then/And 步驟
   - 建立「需要的步驟清單」

4. **對比找出缺少的步驟**
   - **只針對缺少的步驟生成樣板**

5. **輸出檢查結果**

---

## Output

**重要**：輸出僅包含「缺少的」Step Definition 樣板

Step Definition 樣板，格式：

**樣板規範**：
1. **檔案與目錄**：使用目錄分類（`page_setup/`, `actions/`, `navigation/`, `visual_then/`, `state_then/`, `result_then/`）
2. **一個 step 一個 module**：每個 Step Pattern 產出為一個獨立檔案
3. **檔名命名**：用語意化檔名（如 `user_authenticated`, `click_button`）
4. **函數簽名**：從 fixture 解構取得 page 和 world
5. **TODO 註解**：標註事件風暴部位與對應的 Handler Prompt
6. **空方法體**：只有 TODO 註解，等待後續實作

---

## 前端 E2E 測試的核心特色

**與後端 E2E 的關鍵差異**：

| 面向 | 後端 E2E | 前端 E2E |
|------|---------|---------|
| 測試對象 | HTTP API Endpoint | 瀏覽器頁面 UI |
| 測試工具 | API TestClient | Browser Automation |
| 資料庫 | 真實 DB (Testcontainers) | Mock API |
| 認證 | JWT Token in Header | localStorage/cookie |
| Given | DB 寫入 | Mock API + 設定頁面狀態 |
| When | HTTP POST/GET/DELETE | click / fill / navigate |
| Then | 驗證 DB 狀態或 HTTP response | 驗證可見元素、URL、toast |

---

## Decision Rules

### Rule 1: Given 語句識別

#### Pattern 1.1: Given + Page Setup (Auth)
**識別規則**：
- 描述用戶認證狀態
- 常見句型：「已登入」「認證成功」

**輸出** → `Page-Setup-Handler.md`

#### Pattern 1.2: Given + Page Setup (Navigation)
**識別規則**：
- 描述用戶所在頁面
- 常見句型：「在「...」頁面」「在...畫面」

**輸出** → `Page-Setup-Handler.md`

#### Pattern 1.3: Given + Page Setup (API Mock)
**識別規則**：
- 描述 API 回傳的資料
- 常見句型：「API 回傳以下...」「API 回傳錯誤...」

**輸出** → `Page-Setup-Handler.md`

#### Pattern 1.4: Given + Page Setup (Element State)
**識別規則**：
- 描述 UI 元素的初始狀態
- 常見句型：「...顯示為...」

**輸出** → `Page-Setup-Handler.md`

---

### Rule 2: When 語句識別

#### Pattern 2.1: When + Action
**識別規則**：
- 用戶直接操作 UI 元素
- 常見動詞：「點擊」「填入」「輸入」「選擇」「提交」「勾選」

**輸出** → `Action-Handler.md`

#### Pattern 2.2: When + Navigation
**識別規則**：
- 用戶導航到其他頁面
- 常見動詞：「前往」「導航到」「開啟」

**輸出** → `Navigation-Handler.md`

---

### Rule 3: Then 語句識別

#### Pattern 3.1: Then + Visual (Text/Element)
**識別規則**：
- 驗證頁面上可見的文字或元素
- 常見句型：「頁面應顯示...」「應可見」「應不可見」「應顯示以下...」

**輸出** → `Visual-Then-Handler.md`

#### Pattern 3.2: Then + Visual (Form Error)
**識別規則**：
- 驗證表單欄位的錯誤訊息
- 常見句型：「...應顯示錯誤...」

**輸出** → `Visual-Then-Handler.md`

#### Pattern 3.3: Then + Result (Toast/Success/Failure)
**識別規則**：
- 驗證操作的結果回饋
- 常見句型：「應顯示提示...」「應顯示錯誤...」

**輸出** → `Result-Handler.md`

#### Pattern 3.4: Then + Result (Redirect)
**識別規則**：
- 驗證頁面跳轉
- 常見句型：「用戶應被導向...」

**輸出** → `Result-Handler.md`

#### Pattern 3.5: Then + State (URL)
**識別規則**：
- 驗證 URL 路徑
- 常見句型：「URL 應為...」

**輸出** → `State-Then-Handler.md`

---

## Decision Tree

```
讀取 Gherkin 語句
↓
判斷位置（Given/When/Then/And）

Given:
  設定認證狀態（已登入）？
    → Page-Setup-Handler.md
  設定頁面位置（在「...」頁面）？
    → Page-Setup-Handler.md
  Mock API 回應（API 回傳...）？
    → Page-Setup-Handler.md
  設定元素狀態（顯示為...）？
    → Page-Setup-Handler.md

When:
  操作 UI 元素（點擊/填入/選擇/提交）？
    → Action-Handler.md
  頁面導航（前往/開啟）？
    → Navigation-Handler.md

Then:
  驗證可見文字或元素？
    → Visual-Then-Handler.md
  驗證表單欄位錯誤？
    → Visual-Then-Handler.md
  驗證 toast 提示或錯誤訊息？
    → Result-Handler.md
  驗證頁面跳轉？
    → Result-Handler.md
  驗證 URL？
    → State-Then-Handler.md

And:
  繼承前一個 Given/When/Then 的判斷規則
```

---

## Handler Prompt 映射表

| 事件風暴部位 | 位置 | 識別規則 | Handler Prompt |
|------------|------|---------|---------------|
| Page Setup (Auth) | Given | 設定認證狀態 | Page-Setup-Handler.md |
| Page Setup (Navigation) | Given | 設定頁面位置 | Page-Setup-Handler.md |
| Page Setup (API Mock) | Given | Mock API 回應 | Page-Setup-Handler.md |
| User Action | When | 操作 UI 元素 | Action-Handler.md |
| Navigation | When | 頁面導航 | Navigation-Handler.md |
| Visual Assertion | Then | 驗證可見內容 | Visual-Then-Handler.md |
| Result Assertion | Then | 驗證操作結果 | Result-Handler.md |
| State Assertion | Then | 驗證 URL/狀態 | State-Then-Handler.md |

---

## Critical Rules

### R1: 永遠不覆蓋已存在的 Step Definition
### R2: 使用測試框架語法
- 從 fixture 檔匯入裝飾器（根據目錄深度調整相對路徑）
- 每個步驟檔只匯入需要的裝飾器（`Given` 或 `When` 或 `Then`）
### R3: 函數簽名規則
- 使用箭頭函式解構 fixture
- 不需要共享狀態時只解構 `page`
- 需要讀寫共享狀態時加入 `world`
### R4: 只輸出樣板
不生成任何實作程式碼，只生成 import、函數簽名、TODO 註解。
### R5: 保留完整 Gherkin 語句
pattern 中必須包含完整的中文 Gherkin 語句。
### R6: 明確標註事件風暴部位
### R7: 指引正確的 Handler
根據 Decision Tree 指引使用正確的 Handler Prompt。
### R8: 處理 And 語句
And 語句繼承前一個 Given/When/Then 的判斷邏輯。

## Code Patterns

框架特定的語法範例（TypeScript imports、arrow function destructuring、目錄結構）請參考：
`${TECH_STACK_DIR}/01-step-template.patterns.md`
