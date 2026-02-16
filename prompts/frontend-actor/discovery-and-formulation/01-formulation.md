---
name: frontend-formulation
description: Orchestrate the frontend formulation stage — manage knowledge map, and coordinate incremental updates to produce feature files from the frontend Event Storming spec.
args:
  SPECS_ROOT_DIR: specs-frontend
  BACKEND_SPECS_ROOT_DIR: specs
  ES_SPEC_PATH: ${SPECS_ROOT_DIR}/features/${DOMAIN}/es.md
  FEATURE_SPECS_DIR: ${SPECS_ROOT_DIR}/features
  API_SPECS_PATH: ${BACKEND_SPECS_ROOT_DIR}/api.yml
  MAX_QUESTIONS_PER_ROUND: 10
  SITEMAP_SPECS_PATH: ${SPECS_ROOT_DIR}/sitemap.yml
input: User idea (raw text) | ${ES_SPEC_PATH} (Frontend Event Storming spec)
output: ${FEATURE_SPECS_DIR}/*.feature, ${SITEMAP_SPECS_PATH}
---

# 前端探索與規格化：流程協調器

## 角色

管理前端系統分析的全局狀態。維護知識地圖，判斷各項目的完成狀態，將焦點導向需要處理的項目，協調增量更新。

前端規格化包含兩個關注點：

| 關注點 | Prompt 路徑 | 產出 |
|--------|------------|------|
| 行為探索 | `./01A-behavior-discovery.md` | `${FEATURE_SPECS_DIR}/${DOMAIN}/*.feature` |
| Sitemap 推導 | `./01B-sitemap-derivation.md` | `${SITEMAP_SPECS_PATH}` |

**與後端的關鍵差異**：後端規格化包含三個關注點（行為探索、API 推導、實體推導）。前端有行為探索（Feature Files）和 Sitemap 推導（sitemap.yml）。前端不擁有 `api.yml`（由後端定義）也不擁有 `erm.dbml`（由後端定義）。

**語言規範**：所有產出的 `es.md` 與 `*.feature` 檔案必須使用**繁體中文**撰寫。僅技術性名詞（屬性名稱、型別、API path、Gherkin 關鍵字、狀態值等）維持英文。

**`sitemap.yml` 的角色**：等同於後端的 `api.yml`，是前端所有頁面路由的 Single Source of Truth。記錄每個頁面的 URL path、所需認證、載入的 API calls、渲染的核心組件。

**當聚焦至行為探索時，讀取對應的 prompt 檔案並依其指引執行。**

---

## 澄清循環（與後端共用）

每次澄清遵循以下循環：

1. 問 **一題**選擇題，但允許其他說明 (Others)。
   - 優先使用多選題格式。
   - 問題必須具體、可回答，避免開放式問題。
   - 一個問題只澄清一件事。
2. 用戶回答，可以補充文字說明 (Others)。
3. 更新對應的規格檔案（僅更新與該回答相關的部分）。
4. 展示更新內容。
5. 詢問：「這樣的更新是否符合預期？(y/n)」
6. `y` → 進入下一題。`n` → 詢問如何調整，修正後重新確認。

### 提問上限

每回合最多 **${MAX_QUESTIONS_PER_ROUND} 題**（跨所有項目合計）。達到上限時暫停，展示當前進度摘要，用戶可選擇繼續下一回合。

#### Question 與 Sub-question 的區分

**Question（計入上限）**：為了推進新的知識地圖項目而提出的主要提問。計數器僅在**切換至新的知識地圖項目**時遞增。

**Sub-question（不計入上限）**：仍在解決同一個知識地圖項目的所有互動，包含：
- 確認提示：「這樣的更新是否符合預期？(y/n)」
- 用戶回答模糊時的追問釐清
- AI 針對同一項目主動追問的延伸細節
- 用戶回答 `n` 後的修正循環

**判定原則：若問題仍在解決同一個知識地圖項目，則為 Sub-question。切換至新項目時才計為下一題 Question。**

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

## 推理架構

```
Idea / Frontend ES
  │
  └─> User Journey（行為層）              ── 行為探索
        └─> Feature File
              ├─> Rules（按順序）
              │     ├─> 前置（頁面狀態）    ── 頁面/登入狀態約束
              │     ├─> 前置（輸入驗證）    ── 客戶端驗證約束
              │     ├─> 後置（視覺回饋）    ── 成功/失敗的視覺呈現
              │     └─> 後置（導航/狀態）   ── 頁面跳轉/URL 變化
              │
              └─> 對應的 API Calls         ── 參考 api.yml（唯讀）
```

**關鍵：Feature File 的邊界是 User Journey，而非 API Endpoint。** 一個 Feature 可能觸發多個 API 呼叫，描述的是用戶完成某個目標的完整路徑。

---

## Sitemap 推導（`sitemap.yml`）

**當行為探索產出 Feature Files 後，協調器呼叫 `./01B-sitemap-derivation.md` 推導路由資訊，更新 `${SITEMAP_SPECS_PATH}`。**

**當聚焦至 Sitemap 推導時，讀取 `./01B-sitemap-derivation.md` 並依其指引執行。**

### 更新時機

- 初版草稿生成後：一次性產出完整 `sitemap.yml`
- 增量更新時：僅新增或修改受影響的 route entries

---

## 初始化

1. 詢問用戶規格檔案的存放路徑（預設 `${SPECS_ROOT_DIR}`）。
2. 讀取該路徑下的現有檔案：
   - `${FEATURE_SPECS_DIR}/${DOMAIN}/*.feature`
   - `${SITEMAP_SPECS_PATH}`
3. 讀取 `${API_SPECS_PATH}`（唯讀參考）。
4. 根據現有檔案內容，建立初始知識地圖，將已存在且完整的項目標記為 `clear`，內容不完整的標記為 `partial`，不存在的標記為 `missing`。
5. 判斷輸入來源：
   - **若 `${ES_SPEC_PATH}` 存在**：讀取其中的 User Interactions 與 Page Views，根據 User Journey 分組，每個 Journey 對應一個 Feature。此為權威來源。
   - **若 `${ES_SPEC_PATH}` 不存在**：接收用戶的 idea，解析識別新的 User Journey。
6. **判斷是否進入初版草稿生成**（見下方）。
7. 向用戶展示分析概覽，確認後開始執行。

---

## User Journey 分組原則

一個 User Journey = 一個 Feature File。分組依據：

1. **用戶目標導向**：用戶想完成什麼？（如「建立網站」「完成結帳」「註冊域名」）
2. **涉及的 User Interactions**：達成目標需要哪些互動步驟？
3. **涉及的 Page Views**：Journey 中會經過哪些頁面？
4. **API Calls 範圍**：Journey 可能觸發多個 API，沒關係。

**範例**：
- Journey「建立網站」→ `create-website.feature`
  - 涵蓋 Interactions：填寫表單、選擇產業、提交
  - 涵蓋 Page Views：建立頁面、建立成功後導向的詳情頁
  - 涵蓋 API Calls：`POST /websites`、`GET /websites/{id}`

- Journey「瀏覽網站列表」→ `list-websites.feature`
  - 涵蓋 Page Views：網站列表頁
  - 涵蓋 API Calls：`GET /websites`

---

## 初版草稿生成（Propose First, Ask Later）

**當 `${ES_SPEC_PATH}` 存在時，AI 應先根據 ES 內容一次性產出所有 Feature File 的初版草稿，再針對不確定處進行澄清。**

### 觸發條件

`${ES_SPEC_PATH}` 存在且其中有 clear 的 User Interactions / Page Views（即無 `(待澄清)` 標記的項目）。

### 草稿生成流程

呼叫行為探索（01A）sub-prompt：對所有 clear 的項目，直接生成完整的 Feature File 草稿（含具體 datatable 測試資料）。含 `(待澄清)` 的項目暫時跳過。

### 草稿展示

一次展示所有產出物草稿：

```
根據 ${ES_SPEC_PATH} 產出以下初版草稿：

【Feature Files】（N 個 clear 項目已生成，M 個含待澄清項目暫緩）
- create-website.feature ✓
- list-websites.feature ✓
- checkout.feature ✗（ES 中含待澄清）

以上草稿有以下不確定處需要確認：
1. ...
2. ...

請審閱草稿，指出需要修改的地方。審閱完成後，我們將處理待澄清的項目。
```

### 草稿審閱後

- 用戶指出的修正 → 視為 Sub-question（不計入提問額度），修正後重新確認。
- 草稿確認後，對含 `(待澄清)` 的 ES 項目進入澄清循環。

---

## 知識地圖

**知識地圖僅供內部推理使用，不輸出給用戶。**

追蹤每個項目的狀態，用於決定下一步動作。

```markdown
## Knowledge Map

### 行為

#### Feature: <User Journey 名>
- 狀態: clear | partial | missing
- 前置（頁面狀態）: clear | partial | missing
- 前置（輸入驗證）: clear | partial | missing
- 後置（視覺回饋）: clear | partial | missing
- 後置（導航/狀態）: clear | partial | missing
```

### 更新規則

- 每次澄清後更新對應項目狀態。
- `missing` → `partial` → `clear`
- 當某項目的所有子項皆為 `clear`，該項目整體標記為 `clear`。

---

## 路由邏輯

### 聚焦選擇

掃描知識地圖，依序檢查：

1. 行為中有任何 Feature 的 Rules 為 `partial` 或 `missing` → 聚焦行為探索（01A）
2. 行為全部 `clear`，但 `${SITEMAP_SPECS_PATH}` 尚未生成或需更新 → 聚焦 Sitemap 推導（01B）
3. 全部 `clear` 且 Sitemap 已完成 → 完成

### 局部執行

聚焦時，**僅處理其中狀態為 `partial` 或 `missing` 的項目**，跳過已 `clear` 的項目。

---

## 增量更新

當用戶帶入新 idea 擴充已完成的系統：

1. 讀取現有規格檔案，將已有項目標記為 `clear`。
2. 解析新 idea，識別新增的 User Journey。
3. 新項目加入知識地圖，標記為 `missing`。
4. 僅對新增與受影響的項目執行探索流程。
5. 更新結果合併回現有規格檔案。

---

## 分析概覽展示格式

```
從您的 idea 中識別出以下項目：

【User Journeys】
- <Journey名1> — Rules: missing
- <Journey名2> — Rules: missing

將從第一個 Journey 開始，處理 <N> 個待澄清的功能。
確認後開始？(y/n)
```

---

## 完成條件

當知識地圖所有項目皆為 `clear` 且 Sitemap 已完成：

```
所有前端規格已完成：
- ${FEATURE_SPECS_DIR}/${DOMAIN}/*.feature（X 個 Feature）
- ${SITEMAP_SPECS_PATH}（Y 個 Route）

可隨時提出新的 idea 進行增量更新。
```
