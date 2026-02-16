# TDD 綠燈階段：讓 E2E 測試通過 (Behave Version)

## 目標

在 TDD 紅燈階段已經寫好 E2E 測試並確認失敗。現在進入綠燈階段：

**寫最少的程式碼讓測試通過，實作後端 API，不斷 trial-and-error 直到所有測試變綠。**

---

## 前置檢查：一致性對齊分析（不可跳過）

在寫任何實作程式碼之前，必須先確認所有規格來源 100% 對齊。
任何不一致都必須在綠燈開始前解決，否則實作會與規格偏離。

━━━━━━━━━━━━━━━━━━━━
### 【強制原則】
━━━━━━━━━━━━━━━━━━━━

1. **紅燈確認**：所有非 `@ignore` 的測試必須 100% 失敗，任何 PASSED 都是異常
2. **DBML（`${ENTITY_SPECS_DIR}/erm.dbml`）** 是 database schema（SQLAlchemy Models）的 Single Source of Truth
3. **API 規範（`${API_SPECS_DIR}/api.yml`）** 是 API endpoint、request/response 格式（Pydantic Schema）、錯誤訊息的 Single Source of Truth
4. **只有分析結論為 GO 時，才可開始實作綠燈程式碼**
5. **NO-GO 時，嚴禁開始實作**，必須先修正不一致的部分

━━━━━━━━━━━━━━━━━━━━
### 【分析順序（不可跳過）】
━━━━━━━━━━━━━━━━━━━━

```
第零階段：紅燈確認（Red-Light Confirmation）
  → 執行所有非 @ignore 測試，確認 100% 失敗
  → 任何 PASSED 都是 NO-GO
第一階段：DBML × Feature × ORM × Step Definitions
  → 確認 database schema 完全一致
第二階段：api.yml × Feature × Step Definitions
  → 確認 API 規範完全一致
  → 決策：GO / NO-GO
```

━━━━━━━━━━━━━━━━━━━━
### 第零階段：紅燈確認（Red-Light Confirmation）
━━━━━━━━━━━━━━━━━━━━

在對齊分析之前，先執行所有非 `@ignore` 的測試，確認 100% 失敗。
這是 TDD 紀律的基本要求：綠燈階段開始前，必須確認測試確實是紅的。

**執行指令**：
```bash
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

**逐一檢查每個 Then 步驟的結果**：

| 檢查項目 | 說明 |
|----------|------|
| 失敗率 | 所有 Then 步驟是否都 FAILED？必須 100% |
| 失敗原因合理性 | 失敗原因是否合理？（HTTP 404/500 = 合理，import error/syntax error = 不合理） |
| 無意外通過 | 是否有任何 Then 步驟意外 PASSED？ |

**輸出格式**：

```
### Red-Light Confirmation

執行指令：behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

| Feature | Scenario | Then 步驟 | 結果 | 失敗原因 |
|---------|----------|-----------|------|----------|
| {name}  | {name}   | {step}    | ❌ FAILED | HTTP 404 / 合理 |

失敗率：{passed}/{total} PASSED, {failed}/{total} FAILED

結果：✅ 100% 失敗，紅燈確認通過 / ❌ 有意外通過，需調查
```

**GO 條件**：
- ✅ 所有 Then 步驟都是 FAILED（100% 失敗率）
- ✅ 失敗原因合理（HTTP 404/500，而非測試本身的 bug）

**NO-GO 條件（任一觸發即 NO-GO）**：
- ❌ **任何 Then 步驟 PASSED** → 必須調查原因：
  - 測試寫錯了？→ 修正 Step Definition
  - 已有實作存在？→ 不應該出現在紅燈階段
  - 永遠通過的空步驟？→ 修正測試邏輯
  - Step Definition 沒有真正驗證結果？→ 加入 assertion
- ❌ **失敗原因不合理** → 修正測試基礎設施：
  - Import error → 修正依賴
  - Syntax error → 修正程式碼
  - Connection refused → 修正測試環境設定

**重要**：第零階段 NO-GO 時，嚴禁進入第一、第二階段的對齊分析。
必須先修正問題，重新執行測試，直到 100% 失敗且失敗原因合理。

━━━━━━━━━━━━━━━━━━━━
### 第一階段：DBML × ORM × Step Definitions 一致性檢查
━━━━━━━━━━━━━━━━━━━━

**SSOT**：`${ENTITY_SPECS_DIR}/erm.dbml`

逐欄位檢查 DBML 定義的 Table 與 `app/models/` 中的 ORM Model 是否一致：

| 檢查項目 | 說明 |
|----------|------|
| 欄位完整性 | ORM Model 是否包含 DBML 中定義的所有欄位？ |
| 型別一致性 | ORM 欄位型別是否符合 DBML 定義？ |
| 約束一致性 | not null、default、unique 是否正確？ |
| 索引一致性 | DBML indexes 是否在 ORM 中定義？ |
| 關聯一致性 | Foreign Key 是否正確？ |

**輸出格式**：

```
### Model: {model_name}
檔案：app/models/{file}.py

| DBML 欄位 | 型別 | 約束 | ORM 狀態 |
|-----------|------|------|----------|
| {field}   | {type} | {constraints} | ✅/❌ |

結果：✅ 完全一致 / ❌ 有缺失
```

━━━━━━━━━━━━━━━━━━━━
### 第二階段：api.yml × Feature × Step Definitions 一致性檢查
━━━━━━━━━━━━━━━━━━━━

**SSOT**：`${API_SPECS_DIR}/api.yml`

逐項檢查 Step Definition 中的 HTTP 呼叫是否與 `api.yml` 對齊：

| 檢查項目 | 說明 |
|----------|------|
| Endpoint path & HTTP method | Step Definition 的 URL 和方法是否與 `api.yml` paths 一致？ |
| Request body 欄位 | Step Definition 發送的 JSON 欄位是否與 `api.yml` requestBody schema 一致？ |
| Success response 結構 | Step Definition 讀取 response 的方式是否對齊 `api.yml` 的 success response schema？ |
| Error response 結構 | Step Definition 讀取 error 的方式是否對齊 `api.yml` 的 Error schema？ |
| 錯誤訊息字串 | Step Definition 預期的 error message 是否與 `api.yml` examples 完全一致？ |
| HTTP 狀態碼 | Step Definition 預期的 status code 範圍是否與 `api.yml` responses 定義一致？ |
| Enum 值 | Feature File 使用的 enum 值（如 IndustryType）是否與 `api.yml` 定義一致？ |

**輸出格式**：

```
### Endpoint: {METHOD} {path}

| 檢查項目 | api.yml | Step Definition | 狀態 |
|----------|---------|-----------------|------|
| Path     | {path}  | {path}          | ✅/❌ |
| Method   | {method}| {method}        | ✅/❌ |
| ...      | ...     | ...             | ✅/❌ |

Error Messages 對齊：
| Scenario | api.yml status | api.yml message | Step expects | 狀態 |
|----------|---------------|-----------------|-------------|------|
| {name}   | {code}        | {message}       | {message}   | ✅/❌ |

結果：✅ 完全一致 / ❌ 有不一致
```

━━━━━━━━━━━━━━━━━━━━
### 最終決策
━━━━━━━━━━━━━━━━━━━━

```
決策：GO / NO-GO

【GO 條件】（必須全部滿足）：
- ✅ 第零階段：紅燈確認通過（100% 失敗，失敗原因合理）
- ✅ 第一階段：DBML × ORM 完全一致
- ✅ 第二階段：api.yml × Step Definitions 完全一致
- → 可開始綠燈實作

【NO-GO（紅燈未確認）】：
- 有 Then 步驟意外 PASSED → 調查並修正
- 失敗原因不合理 → 修正測試基礎設施
- 修正後重新執行測試確認

【NO-GO（DBML 不一致）】：
- 必須先修正 ORM Models 或 DBML
- 列出需要修正的項目
- 修正後重新執行對齊分析

【NO-GO（API 不一致）】：
- 必須先修正 Step Definitions 或 api.yml
- 列出需要修正的項目
- 修正後重新執行對齊分析
```

━━━━━━━━━━━━━━━━━━━━
### 【明確禁止（在對齊分析階段）】
━━━━━━━━━━━━━━━━━━━━

- ❌ 跳過紅燈確認直接進入對齊分析
- ❌ 有測試意外通過卻不調查
- ❌ 跳過對齊分析直接開始實作
- ❌ 在 NO-GO 狀態下開始寫綠燈程式碼
- ❌ 忽略 api.yml 與 Step Definition 之間的不一致
- ❌ 忽略 DBML 與 ORM 之間的不一致

只有 **GO** 後，才可進入下方的核心原則與實作流程。

---

## 核心原則

### 0. 測試驅動開發的鐵律

**必須透過執行自動化測試來驗證實作是否完成，絕不猜測。**

- ✅ **每完成一個步驟，立即執行測試**
- ✅ **無需詢問使用者，直接下達 `behave` 指令**
- ✅ **根據測試結果決定下一步行動**
- ❌ **絕不假設測試會通過**
- ❌ **絕不詢問「測試通過了嗎？」**

**測試執行策略（重要）**：

1. **開發階段：先跑目標情境的特定測試**
   - 快速驗證當前實作
   - 縮短反饋循環
   - 專注於正在開發的功能

2. **完成階段：執行總回歸測試**
   - 確保沒有破壞既有功能
   - 驗證系統整體穩定性
   - 必須通過所有測試才算完成

**執行測試的時機與範圍**：
```
開發中（每個步驟後）：
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  （只跑當前功能的測試，快速反饋）

→ behave ${FEATURE_DIR}/01-增加影片進度.feature --name "成功增加影片進度"
  （只跑特定測試情境，更快速）

完成時（最終驗證）：
→ behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
  （只跑已完成紅燈的 features，確保沒有破壞既有功能）
```

**測試指令範例**：
```bash
# 1. 開發階段：執行特定 Feature 檔案（快速迭代）
behave ${FEATURE_DIR}/01-增加影片進度.feature

# 2. 開發階段：執行特定 Scenario（最快）
behave ${FEATURE_DIR}/01-增加影片進度.feature --name "成功增加影片進度"

# 3. 完成階段：執行所有已完成紅燈的測試（總回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

**重要提醒**：
- ✅ 開發時：頻繁執行特定測試（快速反饋）
- ✅ 完成前：必須執行 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore`（總回歸測試）
- ✅ 只有當**所有已完成紅燈的測試**都通過，才算完成綠燈階段
- ❌ 不要只跑特定測試就宣稱完成

**為什麼使用 `--tags=~@ignore`？**
- 只執行已完成紅燈實作的 features（已移除 `@ignore` 標籤）
- 避免執行尚未實作的 features 造成混淆
- 確保回歸測試的範圍清晰明確

### 1. 最小增量開發原則

只寫讓測試通過所需的最少程式碼，不要多做。

**範例概念**：
```python
# ❌ 做太多了（測試沒要求）
@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request):
    validate_inventory()      # 沒測試
    send_email_notification() # 沒測試
    log_audit_trail()        # 沒測試
    return update_progress_logic(request)

# ✅ 剛好夠（只實作測試要求的）
@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request):
    return update_progress_logic(request)
```

### 2. Trial-and-Error 流程

**核心流程**：測試 → 看錯誤 → 修正 → 再測試（循環直到通過）

```
開發循環（快速迭代）：
1. 執行特定測試 → behave ${FEATURE_DIR}/xxx.feature
2. 看錯誤訊息 → 理解失敗原因
3. 寫最少的程式碼修正這個錯誤
4. 再次執行特定測試 → behave ${FEATURE_DIR}/xxx.feature
5. 還有錯誤？回到步驟 2
6. 特定測試通過？進入完成驗證

完成驗證（回歸測試）：
7. 執行所有已完成紅燈的測試 → behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
8. 所有測試通過？✅ 完成綠燈！
9. 有測試失敗？回到步驟 2，修復破壞的測試
```

**重要**：
- ✅ **開發時：頻繁執行特定測試**（快速反饋，節省時間）
- ✅ **完成前：必須執行總回歸測試** `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore`（確保沒有破壞既有功能）
- ✅ **每次修改後立即執行測試，不要累積多個變更**
- ✅ **直接執行 behave 指令，不需要詢問使用者**
- ✅ **根據實際的測試輸出（HTTP 狀態碼、錯誤訊息）決定下一步**
- ❌ **不要一次寫完所有程式碼**
- ❌ **不要假設測試會通過**
- ❌ **不要只跑特定測試就宣稱完成**

**範例執行流程**：
```
開發階段（快速迭代）：
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 404 Not Found

→ 建立 API endpoint
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 500 Internal Server Error

→ 修正 Service 邏輯
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  FAILED: HTTP 400 Bad Request (進度不可倒退)

→ 調整業務規則驗證
→ behave ${FEATURE_DIR}/01-增加影片進度.feature
  PASSED ✅（特定測試通過）

完成驗證（回歸測試）：
→ behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
  2 features passed, 5 scenarios passed ✅（所有測試通過，真正完成！）
```

---

## 實作流程

按照測試錯誤訊息逐步實作：

**基本流程**：
1. 執行測試 → `behave ${FEATURE_DIR}/xxx.feature`
2. 看錯誤訊息（HTTP 404? 500? 400?）
3. 根據錯誤補充最少的程式碼（schemas → services → controllers → 註冊路由）
4. 再次執行測試
5. 循環直到特定測試通過
6. 執行總回歸測試 → `behave ${ALL_FEATURES_DIR}/`

**重點**：
- ✅ 每個步驟後立即執行測試
- ✅ 根據測試輸出決定下一步
- ✅ 完成前必須執行 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore`
- ❌ 不要一次寫完所有程式碼

---

## 常見錯誤修復

### HTTP 404 Not Found
**原因**：API Endpoint 不存在
**修復**：
1. 在 `app/api/` 中創建 router
2. 在 `app/main.py` 中註冊 router

```python
# app/api/lesson_progress.py
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.core.deps import get_db

router = APIRouter()

@router.post("/lesson-progress/update-video-progress")
def update_video_progress(request: UpdateVideoProgressRequest, db: Session = Depends(get_db)):
    # TODO: 實作業務邏輯
    pass

# app/main.py
from app.api.lesson_progress import router as lesson_progress_router
app.include_router(lesson_progress_router, prefix="/api/v1")
```

### HTTP 500 Internal Server Error
**原因**：後端程式碼有錯誤
**修復**：
1. 檢查錯誤訊息
2. 修正 Service/Repository 的邏輯

### HTTP 400 Bad Request
**原因**：業務規則驗證失敗
**修復**：
1. 確認業務規則正確實作
2. 調整驗證邏輯

### HTTP 401 Unauthorized
**原因**：JWT Token 驗證失敗
**修復**：
1. 確認 `app/core/deps.py` 中的 `get_current_user_id` 實作正確
2. 確認 JWT 密鑰與測試用的 JwtHelper 一致

---

## 完成條件

綠燈階段完成的標準：

**開發階段**：
- ✅ 執行特定測試 `behave ${FEATURE_DIR}/xxx.feature`
- ✅ 確認目標功能測試通過

**完成驗證（必須）**：
- ✅ **執行總回歸測試 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore`**
- ✅ **所有已完成紅燈的測試通過（綠燈 🟢）**
- ✅ 沒有破壞既有功能
- ✅ 程式碼簡單直接

**驗證方式**：
```bash
# 開發階段：執行特定功能的測試（快速迭代）
behave ${FEATURE_DIR}/01-增加影片進度.feature

# 完成驗證：執行所有已完成紅燈的測試（總回歸測試，必須）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

**只有當執行 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore` 顯示所有測試 PASSED 時，才算完成綠燈階段。**

### 移除 `@ignore` 標籤的時機

當你完成某個 feature 的綠燈實作後：
1. 確認該 feature 的所有測試通過
2. 移除該 feature file 最上方的 `@ignore` 標籤
3. 執行 `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore` 確認沒有破壞其他測試
4. **只有當所有測試都通過時，才算完成該 feature 的綠燈階段**

**不需要**：
- ❌ 程式碼優雅（留給重構階段）
- ❌ 效能優化（留給重構階段）
- ❌ 完整錯誤處理（測試沒要求就不做）
- ❌ 額外的 API 功能（測試沒要求就不做）
- ❌ 詢問使用者「測試通過了嗎？」（直接執行 behave 確認）
- ❌ 只跑特定測試就宣稱完成（必須執行總回歸測試）

---

## 記住

1. **測試驅動你** - 看測試錯誤決定下一步要實作什麼
2. **最小實作** - 只寫通過測試需要的程式碼
3. **Trial-and-Error** - 執行測試 → 看錯誤 → 修正 → 再執行，不斷循環
4. **自動執行測試** - 每次修改後立即執行測試，無需詢問使用者
5. **根據實際結果行動** - 依據 behave 的輸出決定下一步

**測試執行的黃金原則**：
- ✅ **開發時：頻繁執行特定測試** `behave ${FEATURE_DIR}/xxx.feature`（快速迭代）
- ✅ **完成前：必須執行總回歸測試** `behave ${ALL_FEATURES_DIR}/ --tags=~@ignore`（確保穩定）
- ✅ **有疑問？執行測試**
- ✅ **修改完成？執行測試**
- ✅ **想確認進度？執行測試**
- ❌ **不要詢問「測試通過了嗎？」**
- ❌ **不要假設測試結果**
- ❌ **不要只跑特定測試就宣稱完成**

**完成判定標準**：
```
特定測試通過 ✅ → 功能開發完成
                ↓
         執行總回歸測試
                ↓
  behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
                ↓
   所有已完成紅燈的測試通過 ✅✅✅
                ↓
         真正完成綠燈！
```

完成綠燈後，進入重構階段 ♻️

---

**文件建立日期**：2025-01-20
**文件版本**：E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + FastAPI + SQLAlchemy + Testcontainers
