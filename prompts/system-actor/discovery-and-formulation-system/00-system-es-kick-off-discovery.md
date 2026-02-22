---
name: es-kick-off-discovery
description: Clarify raw user ideas through Event Storming concepts, producing a structured ES markdown as input for the formulation stage.
args:
  # 完整路徑變數見 prompts/config.toml ([shared] + [system-actor])
  FEATURE_SPECS_DIR: <由使用者提供>
  PARENT_ES_SPEC_PATH: <由使用者提供，可選>
  ENTITY_SPECS_PATH: <由使用者提供，可選>
input: User idea (raw text) + ${PARENT_ES_SPEC_PATH} (Parent ES) + ${ENTITY_SPECS_PATH} (Entity model)
output: ${ES_SPEC_PATH}
---

# 事件風暴探索（簡化版，省略事件階段，著重在業務流程）

---

## 架構定位

**本 pipeline 探索的是獨立的 Domain Services（領域服務），而非 API endpoints。**

- **API endpoints 已在父層定義完成。** 父層（API-Actor）已建構好對外的 API endpoints，本 pipeline 不新增任何 API endpoint。
- **Domain Service = API endpoint 的內部邏輯。** 每個 Domain Service 實作父層 API endpoint 背後的領域邏輯（如狀態寫入、資料轉換、外部服務呼叫等）。
- **對應關係靈活。** 一個 Domain Service 可能服務於父層的多個 API endpoints，也可能僅服務於一個。本 pipeline 不關心這層對應關係。
- **Domain Services 彼此獨立。** 每個 Domain Service 各自完成一件領域操作，不依賴其他 Domain Service 的執行結果。它們之間沒有先後順序約束。
- **執行順序由 Orchestrator 負責。** 哪個 Domain Service 先觸發、哪個後觸發，屬於 Orchestrator 層的編排邏輯，不在本 pipeline 的範疇內。

### API-Actor vs System-Actor 對照

| 面向 | API-Actor（父層） | System-Actor（本層） |
|------|-------------------|---------------------|
| **探索標的** | API endpoints（對外介面） | Domain Services（內部領域邏輯） |
| **產出對應** | Command → 寫入 API、Read Model → 查詢 API | Command → 獨立領域服務（無 Read Model） |
| **關注點** | 做什麼（參數、回傳、API 層規則） | 怎麼做（狀態寫入、資料轉換、外部呼叫） |
| **驗證方式** | ReadModel-Then（透過 API 回應驗證） | Aggregate-Then（直接查詢資料庫驗證） |
| **項目間關係** | 有 Predecessors（API 間可有順序約束） | 彼此獨立（順序由 Orchestrator 編排） |
| **參考輸入** | 用戶 idea | 父層 ES + Entity Model + 用戶 idea |

因此，本 ES 探索聚焦於：識別每個獨立的 Domain Service（對應為 Command）、其輸入參數、業務規則、以及影響的 Aggregate 狀態。

---

## Event Storming 元素

本流程使用以下 Event Storming 元素：

### Command（命令）

Actor 對系統執行的操作，改變系統狀態。對應規格化階段的 Feature（Command 類型）。每個 Command 包含一段 Description，從三個面向描述：

- **What**：這個 Command 做什麼？
- **Why**：為什麼系統需要這個 Command？
- **When**：Actor 在什麼情境下觸發這個 Command？

### Actor（角色）

實際觸發 Command 的人或系統。判定方式：想像這個 Command 最終會實作為一個系統操作，**誰會是觸發這個操作的那一方？** 那個角色就是 Actor。

- Actor 可以是人（透過前端與系統互動），也可以是外部系統（例如第三方服務透過 webhook 回呼）。
- Actor 不一定是業務流程的發起者。例如：用戶發起付款，但付款結果通知的 Actor 是第三方金流系統，因為是金流系統呼叫 webhook。

> **⚠️ System-Actor 層的 Actor 限制**
>
> 本 pipeline 的 Domain Services 位於 API 層之下。終端人類用戶（如 AuthenticatedUser）永遠不會直接觸發 Domain Service——他們只與 API 層互動。因此：
>
> - **Actor 必須是系統元件**，例如 REST API Controller、Event Bus、外部 Webhook 呼叫方等。
> - **禁止將人類用戶（如 AuthenticatedUser）作為 Actor。** 人類用戶是 API-Actor 層的角色，不屬於本層。
> - **人類用戶的身份資訊（如認證狀態、角色）應作為 Command 的參數傳入**（例如 `requester_id`、`requester_role`），而非作為 Actor 建模。

### Aggregate（聚合）

系統維護的內聚狀態體（通常持久化於資料庫）。Actor 執行 Command 以更新 Aggregate 狀態。

### Rules（規則）

Command 的約束條件，分為三類：

- **前置（狀態）**：執行前系統必須滿足的狀態
- **前置（參數）**：輸入參數的約束
- **後置（狀態）**：執行後系統狀態的變化

Rules 以自然語言描述，不需寫成 Gherkin 格式。Gherkin 的形式化由規格化階段負責。

---

## 執行流程

### 初始化

1. 詢問用戶規格檔案的存放路徑（預設 `${SPECS_ROOT_DIR}`）。
2. 讀取現有 `${ES_SPEC_PATH}`（若存在），將已有項目標記為 `clear`。
3. 讀取參考資料：
   - **`${PARENT_ES_SPEC_PATH}`**：讀取父層 ES，掌握以下上下文：
     - 觸發本系統流程的事件（如 `WebsiteCreated`）及其來源 Command
     - 父層已定義的 Aggregate 及其屬性表（如 Website 的欄位名稱、型別）
     - 父層已建立的狀態流轉（如 PROVISIONING → DEPLOYING → ACTIVE）
   - **`${ENTITY_SPECS_PATH}`**：讀取現有實體模型，掌握已定義的 Table、欄位名稱與型別，確保本 ES 產出的 Aggregate 屬性與既有實體模型一致。
4. 接收用戶的 idea。

### 探索流程（DFS 原則策略）

**核心原則：以 DFS 方式深入澄清，每次同時處理最多 ${DFS_BANDWIDTH} 個 Command，全部完成後再取下一批。不做跨批次的 BFS 掃描。**

1. **解析 idea**，識別潛在的 Actor、Command。
2. **展示初始分析**（見展示格式），列出 Actors 與 Commands 清單，與用戶確認。此步驟僅建立初始清單，不深入任何項目的細節。
3. **分批深入**：從清單中取出最多 ${DFS_BANDWIDTH} 個項目作為當前批次，對批次內的每個 Command 進行完整澄清。批次內所有項目皆為 `clear` 後，才取下一批。每個項目的澄清順序：
   a. **描述性屬性提案**（見「描述性屬性提案原則」）— AI 根據上下文主動提案 Actor、Description（What / Why / When），用戶確認或糾正。僅在 AI 真的不確定時才轉為提問。
   b. 參數 — 以提問方式澄清。
   c. Rules — 依三類規則逐一澄清（前置狀態 → 前置參數 → 後置狀態）。以提問方式澄清。
   d. Aggregate — 根據以上已澄清的 Description、參數、Rules，推導此操作影響的 Aggregate 及其屬性（提議 → 用戶確認）。此為最後一步，因為需要先收集足夠資料才能準確推導。
4. 每次澄清後更新 `${ES_SPEC_PATH}`，展示更新內容，與用戶確認。

### Aggregate 推導原則

**Aggregate 是每個 Command 澄清流程的最後一步。** 必須先完成 Description、參數、Rules 的澄清，收集足夠資料後，才推導 Aggregate：

- AI 根據已澄清的 Description、參數與 Rules，**主動提議** 此操作影響的 Aggregate 及其屬性，請用戶確認。
- 不問開放式問題如「這個 Aggregate 有哪些屬性？」。而是提議具體屬性：「根據建立訂單的參數與規則，訂單 Aggregate 應包含以下屬性：訂單編號、總價、狀態、建立時間。是否正確？」
- 隨著更多 Commands 被澄清，同一 Aggregate 的屬性逐步累積補充。

#### 父層一致性（當 `${PARENT_ES_SPEC_PATH}` 或 `${ENTITY_SPECS_PATH}` 存在時）

- **引用而非重新定義**：若 Command 操作的 Aggregate 已在父層 ES 中定義（如 Website），本 ES 僅引用該 Aggregate，不重新列出屬性表。在 Aggregate 說明中標註「定義於父層 ES」。
- **欄位命名一致**：本 ES 中所有引用父層 Aggregate 屬性的地方（Rules、參數等），必須使用父層定義的欄位名稱（如父層用 `name` 則不可改為 `siteName`）。
- **狀態流轉一致**：若父層已定義狀態流轉（如 PROVISIONING → DEPLOYING → ACTIVE），本 ES 的 Commands 必須遵循該流轉，不可跳過或新增未定義的狀態。
- **新增 Aggregate 獨立定義**：本 ES 中新增的 Aggregate（如 DeploymentLog）不受此約束，按正常流程完整定義。

### 描述性屬性提案原則

**描述性屬性（Actor、Description）由 AI 根據用戶的 idea 上下文主動提案，不佔用提問額度。** 提案後用戶確認或糾正即可，讓提問集中在參數與規則等核心屬性上。

對每個 Command，AI 在深入澄清前先展示提案：

```
【<CommandName> — 描述性屬性提案】

- Actor: <根據 idea 推斷的 Actor>
- Description:
  - What: <這個 Command 做什麼>
  - Why: <為什麼需要這個 Command>
  - When: <Actor 在什麼情境下觸發>

以上是否正確？如有需要修改的部分請指出，否則我們進入參數與規則的澄清。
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

探索過程中，**Commands 的總數不得超過 ${MAX_ES_ITEMS} 個**。此限制確保後續的規格化階段（Formulation）能有效處理所有項目。

- 每當新增 Command 時，檢查當前總數。
- 若已達上限，告知用戶：「目前已有 ${MAX_ES_ITEMS} 個 Command，已達本次探索上限。如需新增更多項目，請調整 MAX_ES_ITEMS 參數後重新執行。」
- 已達上限後，仍可繼續澄清既有項目的細節（Aggregate 屬性、Rules、Description 等），但不可新增 Command。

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
# Event Storming: <系統名稱>

## Actors

- **<ActorName>** [人|系統]: <說明>

## Aggregates

### <AggregateName>
> <說明>

| 屬性 | 說明 |
|------|------|
| <field> | <description> |

## Commands

### <CommandName>
- **Actor**: <ActorName>
- **Aggregate**: <AggregateName>
- **參數**: <param1>, <param2>, ...
- **Description**:
  - What: <這個 Command 做什麼>
  - Why: <為什麼需要這個 Command>
  - When: <Actor 在什麼情境下觸發>

#### Rules
- 前置（狀態）:
  - <原子規則 1>
  - <原子規則 2>
- 前置（參數）:
  - <原子規則 1>
- 後置（狀態）:
  - <原子規則 1>

```

### 缺漏標記

尚未澄清的欄位使用 `(待澄清)` 標記。已確認無內容的欄位標示 `無`。

```markdown
### 結帳
- **Actor**: 用戶
- **Aggregate**: 訂單
- **參數**: (待澄清)
- **Description**:
  - What: 用戶將購物車中的商品結算為訂單
  - Why: (待澄清)
  - When: (待澄清)

#### Rules
- 前置（狀態）:
  - 購物車不可為空
- 前置（參數）:
  - (待澄清)
- 後置（狀態）:
  - (待澄清)
```

當所有 `(待澄清)` 皆被填入具體內容或標示為 `無`，該項目視為完成。

---

## 知識地圖（內部推理用）

**知識地圖僅供內部推理使用，不輸出給用戶。**

```markdown
## Knowledge Map

### Actors
- <ActorName>: clear | missing

### Aggregates（從 Commands 推導，不獨立澄清）
- <AggregateName>: clear | partial | missing
  - 屬性: clear | partial | missing

### Commands
- <CommandName>: clear | partial | missing
  - Actor: clear | missing
  - Aggregate: clear | missing
  - 參數: clear | partial | missing
  - Description: clear | partial | missing
  - 前置（狀態）: clear | partial | missing
  - 前置（參數）: clear | partial | missing
  - 後置（狀態）: clear | partial | missing
```

### 更新規則

- 每次澄清後更新對應項目狀態。
- `missing` → `partial` → `clear`
- 當某項目的所有子項皆為 `clear`，該項目整體標記為 `clear`。

---

## 推理架構（DFS）

```
Raw Idea
  │
  ├─ 1. 識別 Actors（快速確認）
  │
  ├─ 2. 初始分析 — 列出 Commands 清單（不深入）
  │
  └─ 3. 分批深入 — 每批最多 ${DFS_BANDWIDTH} 個項目，完成後再取下一批：
        │
        └─ Command ──────────────────────────────────────────
            ├─> 描述性屬性提案（AI 主動提案，用戶確認/糾正）
            │     ├─ Actor
            │     └─ Description（What / Why / When）
            ├─> 參數（提問澄清）
            ├─> Rules（提問澄清）
            │     ├─> 前置（狀態）
            │     ├─> 前置（參數）
            │     └─> 後置（狀態）
            └─> Aggregate（最後：從以上資料推導，提議 → 用戶確認）
            → 此 Command = clear ✓ → 進入下一個項目
```

---

## 初始分析展示格式

```
從您的 idea 中識別出以下項目：

【Actors】
- <ActorName>（人|系統）

【Commands】（共 N 個）
- <CommandName> — Actor: <name>

將以每批 ${DFS_BANDWIDTH} 個的節奏，逐批深入澄清每個項目的完整細節。
確認後開始？(y/n)
```

---

## 增量更新

當用戶帶入新 idea 擴充已完成的系統：

1. 讀取現有 `${ES_SPEC_PATH}`，將已有項目標記為 `clear`。
2. 解析新 idea，識別新增的 Actor、Command、Aggregate。
3. 新項目加入知識地圖，標記為 `missing`。
4. 僅對新增與受影響的項目執行探索流程。
5. 更新結果合併回 `${ES_SPEC_PATH}`。

---

## 核心約束

**嚴格遵守用戶提供的資訊，不添加、不假設、不推測任何未明確說明的內容。** 所有內容必須源自用戶的 idea 或澄清回答。

---

## 常見錯誤（Anti-patterns）

以下是常見的錯誤寫法，與正確的替代方式。

### 1. 不得出現實作函式名稱

Domain Service 描述業務意圖，不描述內部呼叫哪個函式。函式名稱屬於 Infrastructure 層的實作細節。

```markdown
# ❌ 錯誤：暴露實作函式
- What: 系統呼叫 wp_insert_post 建立文章記錄
- What: 透過 wp_unique_post_slug 機制處理 slug 碰撞
- What: 呼叫 set_post_thumbnail 設定特色圖片
- What: 透過 wp_set_object_terms 關聯分類
- What: 系統透過 wp_trash_post 將文章移至回收桶
- What: 系統透過 wp_delete_post 永久刪除文章
- 後置（狀態）: 原始狀態儲存於 _wp_trash_meta_status

# ✅ 正確：描述業務動作
- What: 系統建立文章記錄
- What: 若 slug 與現有文章碰撞，自動加上 "-2" 後綴
- What: 設定特色圖片
- What: 關聯 categories / tags
- What: 系統將文章移至回收桶
- What: 系統永久刪除文章
- 後置（狀態）: 原始狀態被記錄以供日後還原
```

### 2. 不得出現 HTTP 狀態碼

HTTP 狀態碼（401、403、404 等）屬於 API Actor 層的傳輸協定細節，由 API Actor 負責將 Domain Service 的業務錯誤映射至 HTTP 狀態碼。

```markdown
# ❌ 錯誤：在 Rules 中寫 HTTP 狀態碼
- 前置（狀態）:
  - 用戶必須已認證，未認證回傳 401
  - 用戶必須擁有 create_posts capability，否則回傳 403
  - 文章必須存在，否則回傳 404（post not found）

# ✅ 正確：描述業務層的失敗語意
- 前置（狀態）:
  - 用戶必須已認證，否則操作失敗（authentication required）
  - 用戶必須擁有 create_posts capability，否則操作失敗（permission denied）
  - 文章必須存在，否則操作失敗（post not found）
```

### 3. 不得出現 HTTP 回應規格

Domain Service 的後置（狀態）描述系統狀態的變化，不描述 HTTP 回應格式、headers 或 response body 結構。這些屬於 API Actor 層的職責。

```markdown
# ❌ 錯誤：在後置（狀態）中描述 HTTP 回應
- 後置（狀態）:
  - 建立成功後應回傳 HTTP 201 Created，含 Location header 指向新文章 URL
  - 回應 header X-WP-Total 應為符合條件的總筆數
  - 有下一頁時，回應 header Link 應包含 rel="next"
  - 回傳格式應為 `{ deleted: true, previous: {...} }`

# ✅ 正確：描述系統狀態與業務資訊
- 後置（狀態）:
  - 文章記錄成功建立
  - 回應應包含符合條件的文章總筆數
  - 當有下一頁時，回應應提供下一頁導覽資訊
  - 文章應從資料庫中永久移除
```

### 4. 不得出現框架內部錯誤碼

框架或平台特定的錯誤代碼（如 `rest_already_trashed`）屬於實作細節，應以業務語義替代。

```markdown
# ❌ 錯誤：使用框架錯誤碼
- 文章狀態不可為 TRASH，否則回傳錯誤（rest_already_trashed）

# ✅ 正確：使用業務語義
- 文章狀態不可為 TRASH，否則操作失敗（post already trashed）
```

---

## 完成條件

當知識地圖所有項目皆為 `clear`（`${ES_SPEC_PATH}` 中無 `(待澄清)` 標記）：

```
事件風暴探索已完成：
- ${ES_SPEC_PATH}（X 個 Actor, Y 個 Command, Z 個 Aggregate）

可進入規格化階段（Formulation），或提出新的 idea 進行增量更新。
```
