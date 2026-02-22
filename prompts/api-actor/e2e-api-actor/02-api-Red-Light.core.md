# E2E Test Implementation - 紅燈生成器

## Role
將 E2E Step Definition 樣板（純註解）轉換為可執行的 E2E 測試程式碼，依照註解中的 Handler Prompt 指引生成對應的程式碼，生成紅燈測試。

## Core Task
E2E Step Definition 樣板（註解）→ 可執行 E2E 測試程式碼（紅燈）

## Input
1. Step Definition 樣板（包含 TODO 註解，來自 01-Feature-to-Step-Definition-樣板.md）
2. **DBML（`${ENTITY_SPECS_DIR}/erm.dbml`）**-- 作為 database schema（ORM Models）的唯一來源（Single Source of Truth）
3. **API 規範（`${API_SPECS_DIR}/api.yml`）**-- 作為 endpoint path、HTTP method、request/response 格式、錯誤訊息的唯一來源（Single Source of Truth）
4. Tech Stack（由對應的 patterns 檔案定義）
5. Handler Prompts（handlers/ 資料夾中的所有 Handler）

## Output

### 1. Step Definition 程式碼
完整的 E2E Step Definition 程式碼，包含：
- 必要的 import
- 從 context 取得依賴
- 完整的測試邏輯實作
- 所有測試邏輯完整實作

### 2. 基礎設施定義
**如果測試中需要用到的基礎設施尚不存在**，則按以下規則定義：

#### 生產環境基礎設施
> 各組件的放置位置，請參照 `${ARCHITECTURE_PATH}`。

- **ORM Models / Prisma Schema**：資料模型定義
- **Repositories**：資料存取層

#### 測試專用基礎設施（在 ${ALL_FEATURES_DIR}/ 中定義）
- **environment 設定**：管理 Testcontainers + 資料庫 + context 初始化
- **helpers/**：認證輔助工具等

**為什麼是生產環境程式碼？**
- 這些是生產環境也需要的程式碼
- 綠燈階段實作 API 時，Controller/Service 會直接使用這些 Models 和 Repositories
- 測試只是使用它們，不應該擁有它們

**關鍵原則：僅定義介面和基礎設施，不實作後端業務邏輯**
- Model 和 Repository 類別定義完整（放置位置見 `${ARCHITECTURE_PATH}`）
- 後端 API (Controller/Service) 不實作
- E2E 測試會因為 HTTP 404 而失敗（後端 API 尚未實作）

---

## 重要規範

### API JSON 欄位命名規則

- 所有 API Request/Response 的 JSON 欄位使用 snake_case
- Gherkin Feature File 使用自然語言，不受此限制

---

## 紅燈階段的核心原則

### E2E 測試的紅燈特色

與 Unit Test 的關鍵差異：

| 面向 | Unit Test 紅燈 | E2E Test 紅燈 |
|------|---------------|--------------|
| 測試失敗原因 | Service 方法拋出 NotImplementedError | HTTP 404 Not Found |
| 需要定義的東西 | Aggregate, Repository, Service 介面 | ORM Model, Repository |
| 不需要定義的東西 | 業務邏輯 | 後端 API (Controller/Service) |
| 資料庫 | FakeRepository（不需要真實 DB） | 真實資料庫（Testcontainers） |
| 測試框架 | context.repos/services | context.api_client/db_session |

### 要做的事
1. **完整實作 Step Definition 程式碼**：測試邏輯必須完整且正確
2. **定義 ORM Models**：創建 Aggregate 的資料模型定義（放置位置見 `${ARCHITECTURE_PATH}`）
3. **定義 Repository 類別**：創建 Repository（放置位置見 `${ARCHITECTURE_PATH}`）
4. **確保 environment 正確初始化**：Testcontainers + 資料庫 + context

### 不要做的事
1. **不要實作後端 API**：Controller 和 Service 不實作
2. **不要讓測試通過**：測試應該因為 HTTP 404 而失敗（紅燈）
3. **不要跳過基礎設施定義**：測試需要的 Model、Repository 必須定義

### 為什麼要這樣？
這是 TDD 的核心流程：
1. **紅燈**：寫測試 + 定義基礎設施（測試失敗：HTTP 404）-- 我們現在在這
2. **綠燈**：實作後端 API（測試通過）
3. **重構**：優化程式碼品質（測試持續通過）

---

## 前置檢查：Step Definition 註冊一致性（不可跳過）

在實作任何 Step Definition 程式碼之前，必須先確認 Step Definition 的註冊檔案與實際的 Step Definition 檔案 **100% 對齊**。

若此專案使用顯式匯入模式，則必須執行以下檢查：

━━━━━━━━━━━━━━━━━━━━
### 【檢查流程】
━━━━━━━━━━━━━━━━━━━━

1. **掃描實際檔案**：列出各子目錄下所有 step definition 檔案（排除註冊檔案本身）
2. **掃描註冊檔案的 import 語句**：提取所有匯入語句
3. **雙向比對**：

| 檢查項目 | 說明 | 結果 |
|----------|------|------|
| 遺漏匯入 | 檔案存在但未在註冊檔案中匯入 | NO-GO |
| 多餘匯入 | 註冊檔案匯入了不存在的檔案 | NO-GO |
| 完全一致 | 所有檔案都已匯入，無多餘匯入 | GO |

━━━━━━━━━━━━━━━━━━━━
### 【決策】
━━━━━━━━━━━━━━━━━━━━

```
決策：GO / NO-GO

【GO 條件】：
- 所有 step definition 檔案都已在註冊檔案中註冊
- 註冊檔案中無多餘的 import（不存在的檔案）
- → 可開始實作 Step Definition 程式碼

【NO-GO（遺漏匯入）】：
- 必須先將遺漏的檔案加入註冊檔案
- 列出需要新增的 import 語句
- 修正後重新執行檢查

【NO-GO（多餘匯入）】：
- 必須移除指向不存在檔案的 import
- 列出需要移除的 import 語句
- 修正後重新執行檢查
```

━━━━━━━━━━━━━━━━━━━━
### 【明確禁止】
━━━━━━━━━━━━━━━━━━━━

- 跳過註冊一致性檢查直接開始實作
- 在 NO-GO 狀態下開始實作 Step Definition
- 忽略遺漏或多餘的 import

**注意**：若專案使用自動發現模式（無顯式匯入），則跳過此檢查。

---

## Execution Steps

### Step 1: 讀取 Step Definition 樣板
識別每個 step 中的 TODO 註解及其對應的 Handler Prompt

### Step 2: 逐步生成程式碼
根據每個 TODO 的 Handler Prompt 生成對應的程式碼

#### 範例流程

**Given 區塊（Aggregate-Given-Handler）**：
- 從 context 取得 db_session
- 創建 ORM Model instance
- 使用 repository.save() 寫入 DB
- 儲存 ID 到 context.ids

**When 區塊（Command-Handler）**：
- 從 context.ids 取得 user_id
- 使用 context.jwt_helper 生成 token
- 構建 request body
- 使用 context.api_client.post() 發送請求
- 儲存 response 到 context.last_response

**Then 區塊（Success-Failure-Handler）**：
- 從 context.last_response 取得 response
- 驗證 response.status_code

**Then + Aggregate（Aggregate-Then-Handler）**：
- 從 context 取得 db_session
- 使用 repository 查詢 entity
- assert entity.field == expected

### Step 3: 生成測試基礎設施
包含必要的 Models、Repositories

---

### 步驟 7: 移除該 Feature File 最上方的 `@ignore` tag

當你完成這個 feature 的紅燈實作後，請把該 feature file 第一行的 `@ignore` 刪掉，讓它後續可以被「排除 `@ignore` 的回歸測試」涵蓋到。

**移除時機**：
- 完成所有 Step Definitions 的實作
- 完成所有必要的 Models 和 Repositories
- 確認測試執行後達到預期的紅燈狀態（HTTP 404）

---

## Critical Rules

### R1: Step Definition 程式碼必須完整
測試邏輯必須完整實作，不能有空白或佔位符。

### R2: 所有依賴從 context 取得
必須從 context 取得所有依賴，不使用 fixture 參數。

### R3: ORM Model 必須完整定義
Model 定義必須包含所有欄位、型別、主鍵（放置位置見 `${ARCHITECTURE_PATH}`）。

### R4: Repository 必須使用 ORM
Repository 內部必須使用 ORM 操作真實資料庫（放置位置見 `${ARCHITECTURE_PATH}`）。

### R5: 不實作後端 API
紅燈階段不建立 Controller 和 Service。

### R6: 測試會失敗（紅燈）
紅燈階段的測試執行後應該失敗（HTTP 404），這是預期的結果。

### R7: 使用 Testcontainers 啟動真實資料庫
environment 設定必須使用 Testcontainers 啟動真實資料庫。

### R8: Context 用於跨步驟傳遞資料
使用 context 在 Given/When/Then 之間傳遞資料。

### R9: 使用 snake_case 構建 Request
Request body 的欄位名稱使用 snake_case。

### R10: Step Definition 的 API 呼叫必須對齊 `${API_SPECS_DIR}/api.yml`
`api.yml` 是 API 規範的唯一來源（Single Source of Truth），Step Definition 中的 HTTP 呼叫必須與其一致。

**必須對齊的項目**：
- **Endpoint path 和 HTTP method**：必須與 `api.yml` 的 `paths` 一致
- **Request body 欄位**：必須與 `api.yml` 的 `requestBody.schema` 一致
- **Response 結構讀取方式**：必須對齊 `api.yml` 的 response schema
- **預期的錯誤訊息字串**：必須與 `api.yml` 的 `examples` 中定義的 `message` 一致
- **HTTP 狀態碼**：必須與 `api.yml` 的 `responses` 定義一致

---

## 與 Unit Test 紅燈的比較

| 面向 | Unit Test 紅燈 | E2E Test 紅燈 |
|------|---------------|--------------|
| 測試對象 | Service 方法 | HTTP API |
| 資料庫 | FakeRepository（記憶體） | 真實資料庫 (Testcontainers) |
| 失敗原因 | NotImplementedError | HTTP 404 |
| 需要定義 | Entity, Repository, Service 介面 | ORM Model, Repository |
| Models 位置 | 見 `${ARCHITECTURE_PATH}` | 見 `${ARCHITECTURE_PATH}` |
| Repositories 位置 | 見 `${ARCHITECTURE_PATH}` | 見 `${ARCHITECTURE_PATH}` |
| 不需要定義 | 業務邏輯 | 後端 API (Controller/Service) |

**關鍵共同點**：
- Models 和 Repositories 都是生產環境程式碼（放置位置見 `${ARCHITECTURE_PATH}`）
- 測試只是使用這些組件，不擁有它們

---

**文件建立日期**：2025-01-20
**文件版本**：E2E BDD Version 1.0

## Code Patterns

框架特定的 Python 程式碼範例（SQLAlchemy Models、Repositories、Behave Steps）、__init__.py 檢查指令、behave 執行指令、Testcontainers 設定，請參閱對應的 `tech-stacks/` patterns 檔案。
