> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 留言管理 (Comments) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-comments-controller.php`

## 1. 權限模型

| 操作 | Anonymous | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|-----------|------------|--------|--------|--------------|
| 建立留言 | 依設定 (1) | 允許 | 允許 | 允許 | 允許 | 允許 |
| 指定留言狀態 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 指定 author_ip | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 查看已核准留言 | 允許 | 允許 | 允許 | 允許 | 允許 | 允許 |
| 查看未核准留言 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| edit context | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 列出非 approved 狀態 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 依 author_email 篩選 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 更新留言 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 刪除留言（回收桶） | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |
| 永久刪除留言 | 拒絕 | 拒絕 | 拒絕 | 拒絕 | 允許 | 允許 |

**(1)** 匿名留言需同時滿足：`comment_registration` 選項關閉、`rest_allow_anonymous_comments` filter 回傳 true（預設 false）。

核心能力對應：

- **moderate_comments** — Editor+ 擁有，控制審核、更新、刪除留言的權限。
- 建立留言不需要特殊能力，僅需認證（或符合匿名留言條件）。

## 2. 各操作內部邏輯

### 2.1 CreateComment 建立留言

#### 權限檢查

1. 若未認證：
   - 檢查 `comment_registration` 選項。若開啟，要求認證。
   - 檢查 `rest_allow_anonymous_comments` filter（預設 false）。若為 false，拒絕。
2. 若匿名：必須提供 `author_name` 和 `author_email`，否則回傳 400。
3. 指定 `status` 欄位：需具備 `moderate_comments` 能力（Editor+），否則拒絕。
4. 指定 `author_ip` 欄位：僅具備 `moderate_comments` 的用戶可設定。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| post | 必填。文章必須存在、不在 trash/draft 狀態、`comment_status` 為 `open`。 |
| content | 必填（除非 `allow_empty_comment` filter 回傳 true）。 |
| parent | 若指定，必須存在且屬於同一篇文章。 |
| author_email | 匿名時必填。需為有效 email 格式。 |
| author_name | 匿名時必填。 |
| password | 密碼保護文章需提供正確密碼。 |

#### 商業邏輯

1. 已認證用戶：`author` 自動設為當前用戶 ID，`author_name` 自動設為用戶顯示名稱。
2. 留言預設狀態：
   - 已認證用戶 → `approve`
   - 匿名用戶 → `hold`（待審核）
   - Editor+ 可透過 `status` 參數覆蓋預設值。
3. 重複留言偵測：若留言內容、作者、文章完全相同，回傳 **409 Conflict**（`comment_duplicate`）。
4. 留言洪水控制：同一作者短時間內連續留言，回傳 **400**（`comment_flood`）。
5. `author_ip` 及 `author_user_agent` 由伺服器端自動從請求中擷取。
6. `date` / `date_gmt` 若未提供，自動設為當前時間。
7. `type` 預設為 `"comment"`。

#### 副作用

- 觸發 `wp_insert_comment` action。
- 觸發 `comment_post` action。
- 若留言為核准狀態，觸發通知（`wp_notify_postauthor`）。
- 更新文章的 `comment_count`。

---

### 2.2 GetComment 取得單一留言

#### 權限檢查

1. 留言 `status=approve` 且所屬文章為 `publish` → 公開可讀，無需認證。
2. 留言 `status` 為 `hold`/`spam`/`trash` → 需具備 `moderate_comments`（Editor+）。
3. `context=edit` → 需具備 `moderate_comments`（Editor+）。
4. 密碼保護文章的留言：
   - 一般用戶需透過 `password` 參數提供正確的文章密碼。
   - Editor+ 可繞過密碼限制直接查看。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填。留言必須存在，否則回傳 404。 |
| context | 可選。`view`（預設）/ `edit` / `embed`。 |
| password | 密碼保護文章時需提供。 |

#### 商業邏輯

- 根據 `context` 參數決定回傳欄位範圍（見第 3 節）。
- 非核准留言對無權限用戶顯示為「不存在」（404），而非「拒絕存取」（403），避免洩露留言存在資訊。

#### 副作用

- 無。

---

### 2.3 ListComments 留言列表

#### 權限檢查

1. 未認證用戶：僅可列出 `status=approve` 的留言。
2. 篩選 `status` 為非 `approve` 的值：需具備 `moderate_comments`（Editor+）。
3. 篩選 `author_email`：需具備 `moderate_comments`（Editor+）。
4. `context=edit`：需具備 `moderate_comments`（Editor+）。
5. 密碼保護文章的留言需提供正確密碼（Editor+ 可繞過）。

#### 輸入驗證

| 參數 | 驗證規則 |
|------|---------|
| per_page | 1 ~ 100，預設 10。超過 100 回傳 400。 |
| page | >= 1，預設 1。 |
| orderby | `date` / `date_gmt` / `id` / `include` / `post` / `parent` / `type`，預設 `date`。 |
| order | `asc` / `desc`，預設 `desc`。 |
| post | 文章 ID 或 ID 陣列。 |
| author / author_exclude | 用戶 ID 或 ID 陣列。 |
| parent / parent_exclude | 留言 ID 或 ID 陣列。 |
| include / exclude | 留言 ID 陣列。 |
| search | 搜尋關鍵字。 |
| type | 留言類型（如 `comment`、`pingback`）。 |
| status | `approve` / `hold` / `spam` / `trash`。 |
| after / before | ISO 8601 日期時間字串。 |
| password | 文章密碼。 |

#### 商業邏輯

- 預設回傳 `status=approve`、依 `date desc` 排序、每頁 10 筆。
- 回應 Header 包含分頁資訊：`X-WP-Total`（總筆數）、`X-WP-TotalPages`（總頁數）。
- `orderby=include` 時，按 `include` 參數中的 ID 順序排列。

#### 副作用

- 無。

---

### 2.4 UpdateComment 更新留言

#### 權限檢查

1. 必須已認證。
2. 需具備 `moderate_comments` 能力（Editor+）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填。留言必須存在，否則回傳 404。 |
| content | 可選。留言內容。 |
| status | 可選。`approve` / `hold` / `spam` / `trash`。 |
| author_name | 可選。 |
| author_email | 可選。需為有效 email 格式。 |
| author_url | 可選。需為有效 URL 格式。 |
| date / date_gmt | 可選。ISO 8601 日期時間。 |
| meta | 可選。自訂中繼資料物件。 |

#### 商業邏輯

- 狀態轉換使用對應的內部函式：
  - `approve` ↔ `hold`：`wp_set_comment_status()`
  - 標記為 `spam`：`wp_spam_comment()`
  - 從 `spam` 恢復：`wp_unspam_comment()`
  - 移至 `trash`：`wp_trash_comment()`
  - 從 `trash` 恢復：`wp_untrash_comment()`
- 可同時更新多個欄位。
- `post`、`author`、`type` 等欄位不可透過更新修改。

#### 副作用

- 觸發 `edit_comment` action。
- 狀態變更時觸發對應的 `transition_comment_status` action。
- 更新文章的 `comment_count`。

---

### 2.5 DeleteComment 刪除留言

#### 權限檢查

1. 必須已認證。
2. 需具備 `moderate_comments` 能力（Editor+）。

#### 輸入驗證

| 欄位 | 驗證規則 |
|------|---------|
| id | 必填。留言必須存在，否則回傳 404。 |
| force | 可選。布林值，預設 `false`。 |

#### 商業邏輯

- **`force=false`（預設）**：將留言移至回收桶（`status` 設為 `trash`）。
  - 已在回收桶的留言再次刪除：回傳 **410 Gone**。
- **`force=true`**：永久刪除。
  - 從資料庫中移除留言記錄。
  - 同時移除所有相關的 `comment_meta`。
  - 子留言（children）**不會**被連帶刪除，仍保留在資料庫中。

#### 副作用

- 軟刪除：觸發 `wp_trash_comment` action，更新 `comment_count`。
- 永久刪除：觸發 `delete_comment` action，清除 `comment_meta`，更新 `comment_count`。

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | edit | embed |
|------|:----:|:----:|:-----:|
| id | V | V | V |
| author | V | V | V |
| author_name | V | V | V |
| author_url | V | V | V |
| author_email | - | V | - |
| author_ip | - | V | - |
| author_user_agent | - | V | - |
| content.rendered | V | V | V |
| content.raw | - | V | - |
| date | V | V | V |
| date_gmt | V | V | - |
| link | V | V | V |
| parent | V | V | V |
| post | V | V | - |
| status | V | V | - |
| type | V | V | V |
| meta | V | V | - |

### 刪除操作回應

- **軟刪除**（`force=false`）：回傳留言完整物件，`status` 為 `trash`。
- **永久刪除**（`force=true`）：回傳 `{ "deleted": true, "previous": { ...留言物件 } }`。

## 4. 與 Feature 規格的差異

| 項目 | WordPress Core 行為 | Feature 規格覆蓋狀況 |
|------|-------------------|-------------------|
| `comment_registration` 選項檢查 | 需先檢查此選項才決定是否允許匿名留言 | 已覆蓋（透過「系統允許匿名留言」/「系統不允許匿名留言」步驟） |
| `rest_allow_anonymous_comments` filter | 預設 false，需明確開啟才允許 REST API 匿名留言 | 已合併至「系統允許匿名留言」條件中，未單獨測試 filter |
| 重複留言偵測（409 Conflict） | 相同作者 + 相同內容 + 相同文章 = 409 | **未覆蓋** |
| 留言洪水控制（400） | 同一作者短時間連續留言 = 400 | **未覆蓋** |
| `allow_empty_comment` filter | 可允許空內容留言 | **未覆蓋**（規格假設 content 必填） |
| 文章在 trash/draft 狀態時拒絕留言 | 文章非 publish 狀態時無法留言 | **未覆蓋**（僅測試 `comment_status=closed`，未測試 trash/draft 文章） |
| 已在 trash 的留言再次軟刪除回傳 410 | 回傳 410 Gone | **未覆蓋** |
| `author_ip` 自動擷取 / 僅 moderator 可設定 | 由伺服器自動設定，僅 Editor+ 可手動覆寫 | **未覆蓋** |
| `author_user_agent` 自動擷取 | 由伺服器自動設定 | **未覆蓋** |
| 密碼錯誤回傳差異 | 密碼保護文章提供錯誤密碼 | 已覆蓋（GetComment 有測試錯誤密碼情境） |
| 密碼保護文章建立留言 | Editor+ 可繞過密碼限制 | **未覆蓋**（僅測試 Subscriber 需要密碼，未測試 Editor+ 繞過） |
| Introspect 端點 | `GET /wp/v2/users/me/application-passwords/introspect` | 不適用於此資源 |
