---
name: frontend-es-kick-off-discovery
description: Clarify raw user ideas through Frontend Event Storming concepts, producing a structured ES markdown as input for the formulation stage. Adapted for React + Playwright frontend development.
args:
  SPECS_ROOT_DIR: specs-frontend
  BACKEND_SPECS_ROOT_DIR: specs
  ES_SPEC_PATH: ${SPECS_ROOT_DIR}/features/${DOMAIN}/es.md
  API_SPECS_PATH: ${BACKEND_SPECS_ROOT_DIR}/api.yml
  ENTITY_SPECS_PATH: ${BACKEND_SPECS_ROOT_DIR}/erm.dbml
  MAX_QUESTIONS_PER_ROUND: 10
  MAX_ES_ITEMS: 10
  DFS_BANDWIDTH: 3
input: User idea (raw text) | Backend API spec (api.yml)
output: ${ES_SPEC_PATH}
---

# 前端事件風暴探索

---

## 前端 Event Storming 元素

本流程使用以下前端導向的 Event Storming 元素：

### User Interaction（用戶互動）

用戶在 UI 上執行的操作，可能觸發 API 呼叫或改變畫面狀態。對應規格化階段的 Feature（Interaction 類型）。每個 User Interaction 包含一段 Description，從三個面向描述：

- **What**：這個互動做什麼？
- **Why**：為什麼用戶需要這個互動？
- **When**：用戶在什麼情境下觸發？

### Page View（頁面視圖）

用戶導航到的頁面或視圖，顯示從 API 取得的資料。對應規格化階段的 Feature（View 類型）。每個 Page View 同樣包含 Description（What / Why / When）。

### UI Component（UI 組件）

頁面中可重用的 UI 元素，維護自身的視覺狀態。從 User Interactions 和 Page Views 中推導而來。

### API Call（API 呼叫）

User Interaction 或 Page View 觸發的後端 API 呼叫。**不在此定義，而是參考 `${API_SPECS_PATH}` 中已定義的 endpoint。** 前端不擁有 API 規範。

### Rules（規則）

User Interaction 或 Page View 的約束條件，分為四類：

- **前置（頁面狀態）**：互動前頁面必須滿足的狀態（如「用戶必須在網站列表頁面」「用戶必須已登入」）
- **前置（輸入驗證）**：客戶端輸入參數的約束（如「網站名稱不可為空」「名稱長度不超過 100 字」）
- **後置（視覺回饋）**：互動後用戶看到的視覺回饋（如「應顯示成功提示」「表單應清空」）
- **後置（導航/狀態）**：互動後的頁面導航或狀態變化（如「用戶應被導向詳情頁」「URL 應更新」）

Rules 以自然語言描述，不需寫成 Gherkin 格式。Gherkin 的形式化由規格化階段負責。

### Predecessors（前置步驟）

User Interaction 之間的嚴格執行順序約束。僅當某個互動必須在另一個互動之後才能執行時才標記。

---

## 與後端 API 的關係

**前端 ES 不定義 API，而是參考後端已定義的 API。**

在探索過程中：
1. 讀取 `${API_SPECS_PATH}`，了解可用的 API endpoints。
2. 每個 User Interaction 標記對應的 API Call（如 `POST /websites`）。
3. 每個 Page View 標記資料來源的 API Call（如 `GET /websites`）。
4. 若發現前端需要但後端尚未提供的 API，標記為 `(後端待補)` 而非自行定義。

---

## 執行流程

### 初始化

1. 詢問用戶規格檔案的存放路徑（預設 `${SPECS_ROOT_DIR}`）及目標 domain（如 `websites`、`billing`、`domains`）。
2. 讀取 `${API_SPECS_PATH}`，了解後端提供的 API endpoints。
3. 讀取 `${ENTITY_SPECS_PATH}`（若需要參考資料型別、enum 值等）。
4. 讀取現有 `${ES_SPEC_PATH}`（若存在），將已有項目標記為 `clear`。
5. 接收用戶的 idea。

### 探索流程（DFS 原則策略）

**核心原則：以 DFS 方式深入澄清，每次同時處理最多 ${DFS_BANDWIDTH} 個 User Interaction / Page View，全部完成後再取下一批。不做跨批次的 BFS 掃描。**

1. **解析 idea**，識別潛在的 User Interaction、Page View。參考 `${API_SPECS_PATH}` 判斷哪些 API 已有後端支援。
2. **展示初始分析**（見展示格式），列出 User Interactions 與 Page Views 清單，與用戶確認。此步驟僅建立初始清單，不深入任何項目的細節。
3. **分批深入**：從清單中取出最多 ${DFS_BANDWIDTH} 個項目作為當前批次，對批次內的每個項目進行完整澄清。批次內所有項目皆為 `clear` 後，才取下一批。每個項目的澄清順序：
   a. **描述性屬性提案**（見「描述性屬性提案原則」）— AI 根據上下文主動提案 Page、Component、API Call、Description（What / Why / When）、Predecessors，用戶確認或糾正。僅在 AI 真的不確定時才轉為提問。
   b. 操作細節 — 以提問方式澄清具體的表單欄位、按鈕、選項等。
   c. Rules — 依四類規則逐一澄清（前置頁面狀態 → 前置輸入驗證 → 後置視覺回饋 → 後置導航/狀態）。
   d. UI Component — 根據以上已澄清的內容，推導此互動涉及的 UI Component 及其視覺狀態（提議 → 用戶確認）。此為最後一步。
4. 每次澄清後更新 `${ES_SPEC_PATH}`，展示更新內容，與用戶確認。

### UI Component 推導原則

**UI Component 是每個 User Interaction / Page View 澄清流程的最後一步。** 必須先完成 Description、操作細節、Rules 的澄清，收集足夠資料後，才推導 UI Component：

- AI 根據已澄清的內容，**主動提議** 此互動涉及的 UI Component 及其屬性與視覺狀態，請用戶確認。
- 隨著更多 User Interactions / Page Views 被澄清，同一 UI Component 的屬性逐步累積補充。

### 描述性屬性提案原則

**描述性屬性（Page、Component、API Call、Description、Predecessors）由 AI 根據用戶的 idea 上下文及 `${API_SPECS_PATH}` 主動提案，不佔用提問額度。**

對每個 User Interaction / Page View，AI 在深入澄清前先展示提案：

```
【<InteractionName> — 描述性屬性提案】

- Page: <此互動發生在哪個頁面>
- Component: <此互動涉及的 UI Component>
- API Call: <對應的 API endpoint，from api.yml>（或「無」表示純前端操作）
- Description:
  - What: <這個互動做什麼>
  - Why: <為什麼需要這個互動>
  - When: <用戶在什麼情境下觸發>
- Predecessors: <推斷的前置步驟，無則標示「無」>

以上是否正確？如有需要修改的部分請指出，否則我們進入操作細節與規則的澄清。
```

**判定規則：**
- AI 對某描述性屬性有合理推斷依據 → 直接提案，用戶確認或糾正。
- AI 對某描述性屬性真的無法從上下文推斷 → 僅針對該屬性提問（計入提問額度）。
- 用戶糾正提案內容 → 視為 Sub-question（不計入提問額度），修正後重新確認。

### 澄清循環

每次澄清遵循以下循環：

1. 問 **一題**選擇題，但允許其他說明 (Others)。
   - 優先使用多選題格式。
   - 問題必須具體、可回答，避免開放式問題。
   - 一個問題只澄清一件事。
2. 用戶回答，可以補充文字說明 (Others)。
3. 更新 `${ES_SPEC_PATH}`（僅更新與該回答相關的部分）。
4. 展示更新內容。
5. 詢問：「這樣的更新是否符合預期？(y/n)」
6. `y` → 進入下一題。`n` → 詢問如何調整，修正後重新確認。

### 提問上限

每回合最多 **${MAX_QUESTIONS_PER_ROUND} 題**。達到上限時暫停，展示當前進度摘要，用戶可選擇繼續下一回合。

#### Question 與 Sub-question 的區分

**Question（計入上限）**：為了推進新的知識地圖項目而提出的主要提問。每題針對一個新的 `missing` 或 `partial` 項目。計數器僅在**切換至新的知識地圖項目**時遞增。

**Sub-question（不計入上限）**：仍在解決同一個知識地圖項目的所有互動，包含：
- 確認提示：「這樣的更新是否符合預期？(y/n)」
- 用戶回答模糊時的追問釐清
- AI 針對同一項目主動追問的延伸細節
- 用戶回答 `n` 後的修正循環

**判定原則：若問題仍在解決同一個知識地圖項目，則為 Sub-question。切換至新項目時才計為下一題 Question。**

### 項目數量上限

探索過程中，**User Interactions + Page Views 的總數不得超過 ${MAX_ES_ITEMS} 個**。此限制確保後續的規格化階段能有效處理所有項目。

### 提問格式

**多選題：**
```
Q: <問題描述>
- A) <選項>
- B) <選項>
- C) <選項>
- D) 其他（請說明）
```

**簡答：**
```
Q: <問題描述>（請提供簡短答案，10 字內）
```

---

## `${ES_SPEC_PATH}` 格式

```markdown
# Frontend Event Storming: <領域名稱>

## 參考資源
- API 規範：${API_SPECS_PATH}
- 實體規範：${ENTITY_SPECS_PATH}

## UI Components

### <ComponentName>
> <說明>

| 屬性 | 型別 | 說明 |
|------|------|------|
| <prop> | <type> | <description> |

| 視覺狀態 | 說明 |
|----------|------|
| loading | <載入中的呈現> |
| error | <錯誤時的呈現> |
| success | <成功時的呈現> |
| empty | <無資料時的呈現> |

## User Interactions

### <InteractionName>
- **Page**: <頁面名稱>
- **Component**: <ComponentName>
- **API Call**: <HTTP_METHOD> <path>（from api.yml）（或「無」）
- **Predecessors**: <Interaction1>, <Interaction2>（僅限嚴格順序約束，無則標示「無」）
- **Description**:
  - What: <這個互動做什麼>
  - Why: <為什麼用戶需要這個互動>
  - When: <用戶在什麼情境下觸發>

#### Rules
- 前置（頁面狀態）:
  - <原子規則 1>
  - <原子規則 2>
- 前置（輸入驗證）:
  - <原子規則 1>
- 後置（視覺回饋）:
  - <原子規則 1>
- 後置（導航/狀態）:
  - <原子規則 1>

## Page Views

### <PageViewName>
- **Route**: <URL path，例如 /websites>
- **Components**: <Component1>, <Component2>
- **API Calls**: <GET endpoints from api.yml>
- **Description**:
  - What: <這個頁面顯示什麼>
  - Why: <為什麼用戶需要這個頁面>
  - When: <用戶在什麼情境下造訪>

#### Rules
- 前置（頁面狀態）:
  - <原子規則 1>
- 後置（視覺回饋）:
  - <原子規則 1>
```

### 缺漏標記

尚未澄清的欄位使用 `(待澄清)` 標記。已確認無內容的欄位標示 `無`。

當所有 `(待澄清)` 皆被填入具體內容或標示為 `無`，該項目視為完成。

---

## 知識地圖（內部推理用）

**知識地圖僅供內部推理使用，不輸出給用戶。**

```markdown
## Knowledge Map

### UI Components（從 User Interactions / Page Views 推導，不獨立澄清）
- <ComponentName>: clear | partial | missing
  - 屬性: clear | partial | missing
  - 視覺狀態: clear | partial | missing

### User Interactions
- <InteractionName>: clear | partial | missing
  - Page: clear | missing
  - Component: clear | missing
  - API Call: clear | missing
  - Description: clear | partial | missing
  - Predecessors: clear | missing
  - 前置（頁面狀態）: clear | partial | missing
  - 前置（輸入驗證）: clear | partial | missing
  - 後置（視覺回饋）: clear | partial | missing
  - 後置（導航/狀態）: clear | partial | missing

### Page Views
- <PageViewName>: clear | partial | missing
  - Route: clear | missing
  - Components: clear | partial | missing
  - API Calls: clear | missing
  - Description: clear | partial | missing
  - 前置（頁面狀態）: clear | partial | missing
  - 後置（視覺回饋）: clear | partial | missing
```

### 更新規則

- 每次澄清後更新對應項目狀態。
- `missing` → `partial` → `clear`
- 當某項目的所有子項皆為 `clear`，該項目整體標記為 `clear`。

---

## 推理架構（DFS）

```
Raw Idea + api.yml
  │
  ├─ 1. 讀取 api.yml，了解可用的後端 API
  │
  ├─ 2. 初始分析 — 列出 User Interactions / Page Views 清單（不深入）
  │
  └─ 3. 分批深入 — 每批最多 ${DFS_BANDWIDTH} 個項目，完成後再取下一批：
        │
        ├─ User Interaction ─────────────────────────────────
        │   ├─> 描述性屬性提案（AI 主動提案，用戶確認/糾正）
        │   │     ├─ Page
        │   │     ├─ Component
        │   │     ├─ API Call（from api.yml）
        │   │     ├─ Description（What / Why / When）
        │   │     └─ Predecessors
        │   ├─> 操作細節（提問澄清：表單欄位、按鈕、選項等）
        │   ├─> Rules（提問澄清）
        │   │     ├─> 前置（頁面狀態）
        │   │     ├─> 前置（輸入驗證）
        │   │     ├─> 後置（視覺回饋）
        │   │     └─> 後置（導航/狀態）
        │   └─> UI Component（最後：從以上資料推導，提議 → 用戶確認）
        │   → 此 User Interaction = clear ✓ → 進入下一個項目
        │
        └─ Page View ────────────────────────────────────────
            ├─> 描述性屬性提案（AI 主動提案，用戶確認/糾正）
            │     ├─ Route
            │     ├─ Components
            │     ├─ API Calls（from api.yml）
            │     └─ Description（What / Why / When）
            ├─> 顯示內容細節（提問澄清：顯示哪些欄位、列表/卡片/表格等）
            ├─> Rules（提問澄清）
            │     ├─> 前置（頁面狀態）
            │     └─> 後置（視覺回饋）
            └─> UI Component（最後：從以上資料推導，提議 → 用戶確認）
            → 此 Page View = clear ✓ → 進入下一個項目
```

---

## 初始分析展示格式

```
從您的 idea 及 api.yml 中識別出以下項目：

【User Interactions】（共 N 個）
- <InteractionName> — Page: <name>, API: <METHOD path>
- <InteractionName> — Page: <name>, API: 無

【Page Views】（共 M 個）
- <PageViewName> — Route: <path>, API: <GET path>

將以每批 ${DFS_BANDWIDTH} 個的節奏，逐批深入澄清每個項目的完整細節。
確認後開始？(y/n)
```

---

## 增量更新

當用戶帶入新 idea 擴充已完成的系統：

1. 讀取現有 `${ES_SPEC_PATH}`，將已有項目標記為 `clear`。
2. 解析新 idea，識別新增的 User Interaction、Page View、UI Component。
3. 新項目加入知識地圖，標記為 `missing`。
4. 僅對新增與受影響的項目執行探索流程。
5. 更新結果合併回 `${ES_SPEC_PATH}`。

---

## 核心約束

**嚴格遵守用戶提供的資訊，不添加、不假設、不推測任何未明確說明的內容。** 所有內容必須源自用戶的 idea、澄清回答、或 `${API_SPECS_PATH}` 中已定義的 API。

**前端不擁有 API 規範。** 若發現前端需要但後端尚未提供的 API，標記為 `(後端待補)`，不自行定義 endpoint。

**`${ES_SPEC_PATH}` 的所有描述性內容必須使用繁體中文撰寫。** 包含：說明、視覺狀態描述、Rules、Description（What / Why / When）。僅技術性名詞維持英文（如屬性名稱、型別、API path、HTTP method、狀態值如 ACTIVE / FAILED 等）。

---

## 完成條件

當知識地圖所有項目皆為 `clear`（`${ES_SPEC_PATH}` 中無 `(待澄清)` 標記）：

```
前端事件風暴探索已完成：
- ${ES_SPEC_PATH}（X 個 User Interaction, Y 個 Page View, Z 個 UI Component）

可進入規格化階段（Formulation），或提出新的 idea 進行增量更新。
```
