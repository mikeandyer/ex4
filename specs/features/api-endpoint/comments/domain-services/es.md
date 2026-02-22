# Event Storming: Comments Domain Services

> 本 ES 探索的是 Comments（留言）的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/comments/` 下各 `.feature` 檔案。

---

## Actors

- **CommentsController** [系統]: Comments REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Comment
> 留言記錄，關聯至特定文章。支援階層式串聯留言（透過 parent 欄位）。留言有四種狀態：approve（已核准）、hold（待審核）、spam（垃圾留言）、trash（回收桶）。已認證用戶與匿名用戶（依網站設定）均可建立留言。

| 屬性 | 說明 |
|------|------|
| `id` | 留言的唯一識別碼，由系統自動產生 |
| `post` | 所屬文章的 ID |
| `author` | 留言作者的用戶 ID（匿名留言為 0） |
| `author_name` | 留言作者的顯示名稱 |
| `author_email` | 留言作者的 email（匿名留言時必填） |
| `author_url` | 留言作者的網址（選填） |
| `author_ip` | 留言者的 IP 位址，由系統自動擷取 |
| `author_user_agent` | 留言者的 User Agent，由系統自動擷取 |
| `content` | 留言內容（包含 rendered 與 raw） |
| `date` | 留言建立時間（ISO 8601 格式） |
| `date_gmt` | 留言建立時間（GMT，ISO 8601 格式） |
| `link` | 留言的永久連結 |
| `parent` | 父留言的 ID，0 表示頂層留言 |
| `status` | 留言狀態：approve、hold、spam、trash |
| `type` | 留言類型，預設為 `comment`（也可能為 pingback 等） |
| `meta` | 自訂中繼資料（key-value 物件） |

---

## Create Comment 領域服務

> 描述父層 `CreateComment` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckCreateCommentPermissions
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `allow_anonymous`, `status`（nullable）
- **Description**:
  - What: 系統驗證請求者是否具備建立留言的權限。已認證用戶可直接建立留言；匿名用戶需系統允許匿名留言。指定留言狀態需 Editor 以上角色。
  - Why: 留言建立的權限模型較複雜，需依據認證狀態、匿名留言設定、以及是否指定狀態進行多重判斷。
  - When: CommentsController 收到建立留言的請求後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - 若未認證且系統不允許匿名留言，操作失敗（authentication required）
  - 若指定 `status` 欄位，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateCommentInput
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `post`, `content`, `parent`（nullable）, `author_name`（nullable）, `author_email`（nullable）, `password`（nullable）, `is_anonymous`
- **Description**:
  - What: 系統驗證建立留言的所有輸入參數，包含必填欄位（post、content）、文章存在性與留言開放狀態、匿名留言的 author_name/author_email 必填、parent 留言的有效性與歸屬、密碼保護文章的密碼驗證。
  - Why: 留言的驗證規則涉及多個關聯實體（文章、父留言），需在寫入前確保所有關聯的完整性。
  - When: 系統需驗證建立留言請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `post` 為必填，未提供時操作失敗（post is required）
  - `post` 對應的文章必須存在，否則操作失敗（post not found）
  - 文章的 `comment_status` 必須為 open，否則操作失敗（comments are closed for this post）
  - `content` 為必填，未提供時操作失敗（content is required）
  - 匿名留言時，`author_name` 為必填，否則操作失敗（author_name is required for anonymous comments）
  - 匿名留言時，`author_email` 為必填，否則操作失敗（author_email is required for anonymous comments）
  - `parent` 若提供，必須為已存在的留言，否則操作失敗（parent comment not found）
  - `parent` 若提供，必須屬於同一篇文章，否則操作失敗（parent comment does not belong to this post）
  - 密碼保護文章需提供正確密碼，否則操作失敗（password required）
- 後置（狀態）:
  - 無

---

#### InsertCommentRecord
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `requester_id`（nullable）, `post`, `content`, `parent`（nullable）, `author_name`（nullable）, `author_email`（nullable）, `author_url`（nullable）, `status`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統建立留言記錄，設定預設值（已認證用戶的 author/author_name 自動填入、status 依認證狀態決定），並處理自訂中繼資料設定。
  - Why: 這是建立留言流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將留言資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 已認證用戶：`author` 自動設為 `requester_id`，`author_name` 自動設為用戶顯示名稱
  - 已認證用戶：`status` 預設為 `approve`
  - 匿名用戶：`status` 預設為 `hold`（待審核）
  - Editor 以上可透過 `status` 參數覆蓋預設值
  - `type` 預設為 `comment`
  - `date` 自動設為當前時間
  - `author_ip` 與 `author_user_agent` 由系統自動從請求中擷取
  - 指定 `parent` 時，留言的 parent 應為指定值
  - 指定 `author_url` 時，留言的 author_url 應為指定值
  - 指定 `meta` 時，留言應設定對應的自訂中繼資料

---

#### UpdatePostCommentCount
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `post_id`
- **Description**:
  - What: 系統在建立留言後更新文章的留言計數。
  - Why: 文章的 comment_count 需與實際留言數保持一致。
  - When: 留言成功建立後，系統需更新對應文章的留言計數。

##### Rules
- 前置（狀態）:
  - 文章必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章的 comment_count 應更新為正確的留言數量

---

## Get Comment 領域服務

> 描述父層 `GetComment` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveCommentAccess
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `requester_id`（nullable）, `requester_role`（nullable）, `context`
- **Description**:
  - What: 系統根據留言狀態、請求者身份與 context，判定請求者是否有權存取該留言。已核准留言為公開存取；非核准留言僅 Editor 以上可查看。非核准留言對無權限用戶顯示為「不存在」。
  - Why: 不同狀態的留言有不同的可見性規則，需避免洩漏非核准留言的存在資訊。
  - When: 系統需判定某用戶是否有權存取指定留言。

##### Rules
- 前置（狀態）:
  - 留言必須存在，否則操作失敗（comment not found）
- 前置（參數）:
  - `context` 為 edit 時，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `context` 為 edit 時，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - status 為 approve 且所屬文章為 publish 時，任何人（含未認證）可存取
  - status 為 hold / spam / trash 時，僅 Editor 以上可存取
  - 無權存取的非核准留言，操作失敗（comment not found），而非「拒絕存取」

---

#### ResolveCommentPasswordProtection
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `provided_password`（nullable）, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統處理密碼保護文章之留言的存取：一般用戶需提供正確的文章密碼，Editor 以上可繞過密碼限制。
  - Why: 密碼保護文章的留言需額外驗證密碼，避免未授權存取。
  - When: 系統需判定某用戶是否可讀取密碼保護文章之留言。

##### Rules
- 前置（狀態）:
  - 留言必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章未設密碼時，直接允許存取
  - 提供正確密碼時，允許存取
  - 提供錯誤密碼時，操作失敗（incorrect password）
  - 未提供密碼時，操作失敗（password required）
  - Editor 以上無需密碼即可存取密碼保護文章的留言

---

#### FilterCommentResponseByContext
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏敏感欄位（author_email、author_ip），edit 提供完整資料，embed 僅回傳精簡欄位。
  - When: 系統需依照請求的 context 決定留言回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
- 後置（狀態）:
  - view context 回傳：id、author、author_name、author_url、content.rendered、date、date_gmt、link、parent、post、status、type、meta
  - view context 不包含：author_email、author_ip、author_user_agent、content.raw
  - edit context 回傳所有欄位，包含 author_email、author_ip、author_user_agent、content.raw
  - embed context 僅回傳精簡欄位：id、author、author_name、author_url、content.rendered、date、link、parent、type
  - embed context 不包含：author_email、status、post、date_gmt、meta

---

## List Comments 領域服務

> 描述父層 `ListComments` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListCommentsPermissions
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `requested_status`（nullable）, `author_email`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，驗證請求者是否有權以指定條件查詢留言列表。篩選非 approve 狀態、篩選 author_email、使用 edit context 均需 Editor 以上。
  - Why: 未認證用戶僅可列出已核准留言，敏感篩選條件（如 author_email）需限制權限。
  - When: 系統需決定某用戶是否有權以指定條件查詢留言列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `requested_status` 為非 approve 的值，`requester_role` 必須為 Editor 以上，否則操作失敗（authentication required 或 permission denied）
  - 若提供 `author_email` 篩選，`requester_role` 必須為 Editor 以上
  - 若 `context` 為 edit，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 edit，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 未認證用戶僅可列出 status 為 approve 的留言

---

#### ApplyCommentQueryFilters
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `post`（nullable）, `author`（nullable）, `author_exclude`（nullable）, `author_email`（nullable）, `parent`（nullable）, `parent_exclude`（nullable）, `include`（nullable）, `exclude`（nullable）, `search`（nullable）, `type`（nullable）, `status`, `after`（nullable）, `before`（nullable）, `password`（nullable）
- **Description**:
  - What: 系統將各種查詢參數套用至留言集合進行篩選，包含文章篩選（post）、作者篩選（author/author_exclude/author_email）、串聯篩選（parent/parent_exclude）、ID 篩選（include/exclude）、全文搜尋（search）、類型篩選（type）、日期範圍（after/before）、密碼保護文章驗證。
  - Why: 列表查詢支援多種篩選維度，需逐一套用查詢條件以縮小結果集。
  - When: 系統需對留言集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 預設僅回傳 status 為 approve 的留言
  - 指定 post 時，結果僅包含該文章（或多篇文章）的留言
  - 指定 author 時，結果僅包含該作者的留言
  - 指定 author_exclude 時，結果排除該作者的留言
  - 指定 author_email 時，結果僅包含該 email 的留言
  - 指定 parent 為 0 時，結果僅包含頂層留言
  - 指定 parent 為特定 ID 時，結果僅包含該留言的子留言
  - 指定 include 時，結果僅包含指定 ID 的留言
  - 指定 exclude 時，結果排除指定 ID 的留言
  - 指定 search 時，對留言內容進行全文搜尋
  - 指定 type 時，結果僅包含指定類型的留言（如 comment、pingback）
  - 指定 after 時，結果僅包含該時間之後的留言
  - 指定 before 時，結果僅包含該時間之前的留言
  - 密碼保護文章的留言需提供正確密碼（Editor 以上可繞過）

---

#### BuildCommentPaginatedResponse
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_ids`, `page`, `per_page`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對留言 ID 集合執行排序、分頁，並依 context 對每則留言的回應欄位進行過濾。
  - Why: 留言列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。
  - When: 系統需對留言 ID 集合進行排序、分頁組裝，並依 context 過濾各留言的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 date，`order` 預設為 desc
  - `orderby` 為 date 時，依留言日期排序
  - `orderby` 為 date_gmt 時，依 GMT 日期排序
  - `orderby` 為 id 時，依留言 ID 排序
  - `orderby` 為 include 時，依 include 參數中的 ID 順序排列
  - `orderby` 為 post 時，依文章 ID 排序
  - `orderby` 為 parent 時，依父留言 ID 排序
  - `orderby` 為 type 時，依留言類型排序
  - 回應應包含符合條件的留言總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - view context（預設）：每則留言回傳標準欄位，不含 author_email、author_ip、content.raw
  - edit context：每則留言回傳所有欄位含 author_email、author_ip、content.raw
  - embed context：每則留言僅回傳精簡欄位

---

## Update Comment 領域服務

> 描述父層 `UpdateComment` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckUpdateCommentPermissions
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新留言的權限（moderate_comments 能力）。需 Editor 以上角色。
  - Why: 留言更新與審核為管理操作，需確保僅有權限的用戶可執行。
  - When: CommentsController 收到更新留言的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 留言必須存在，否則操作失敗（comment not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyCommentPartialUpdate
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `content`（nullable）, `status`（nullable）, `author_name`（nullable）, `author_email`（nullable）, `author_url`（nullable）, `date`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統對留言執行部分更新，僅更新請求中提供的欄位。支援內容更新、狀態轉換（approve↔hold、標記 spam、移至 trash）、作者資訊更新、日期更新及中繼資料更新。
  - Why: 實現 PATCH 語義，讓管理員可部分更新留言的各欄位，特別是狀態審核功能。
  - When: 系統需對留言欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 留言必須存在（comment_id 對應的留言記錄已存在）
- 前置（參數）:
  - `author_email` 若提供，需為有效 email 格式
  - `author_url` 若提供，需為有效 URL 格式
  - `status` 若提供，必須為 approve / hold / spam / trash 之一
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 指定 `content` 時，留言內容應更新為指定值
  - 指定 `status` 時，留言狀態應更新為指定值（支援 approve↔hold、標記 spam、從 spam 恢復等狀態轉換）
  - 指定 `author_name` 時，作者名稱應更新為指定值
  - 指定 `author_email` 時，作者 email 應更新為指定值
  - 指定 `author_url` 時，作者網址應更新為指定值
  - 指定 `date` 時，留言日期應更新為指定值
  - 指定 `meta` 時，自訂中繼資料應更新為指定值
  - 可同時更新多個欄位（如同時更新 content 和 status）
  - `post`、`author`、`type` 不可透過更新修改

---

## Delete Comment 領域服務

> 描述父層 `DeleteComment` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service（TrashComment、ForceDeleteComment）。

### Commands

#### TrashComment
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將留言移至回收桶。留言狀態變更為 trash。
  - Why: 提供「軟刪除」機制，讓留言不會被立即永久移除。
  - When: 系統收到刪除留言請求（未指定 force=true）時執行。

##### Rules
- 前置（狀態）:
  - 留言必須存在，否則操作失敗（comment not found）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 留言狀態應變更為 trash
  - 從 approve、hold、spam 等任何非 trash 狀態刪除均移至回收桶
  - 回收桶中的留言仍可被 Editor 以上查詢
  - 文章的 comment_count 應相應更新

---

#### ForceDeleteComment
- **Actor**: CommentsController
- **Aggregate**: Comment
- **參數**: `comment_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統永久刪除留言。從資料庫中移除留言記錄及所有相關的 comment_meta。子留言（children）不會被連帶刪除。
  - Why: 提供永久移除留言的能力，徹底清除留言及其中繼資料。
  - When: 系統收到刪除留言請求（指定 force=true）時執行。

##### Rules
- 前置（狀態）:
  - 留言必須存在，否則操作失敗（comment not found）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 留言應從資料庫中永久移除
  - 留言的所有 comment_meta 應一併移除
  - 子留言（children）不會被連帶刪除，仍保留在資料庫中
  - 可永久刪除任何狀態的留言（包含 trash、approve 等）
  - 文章的 comment_count 應相應更新

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | 父層 API Operation |
|----------------|--------------------------|-------------------|
| CheckCreateCommentPermissions | `comments-create-comment.feature` | CreateComment |
| ValidateCreateCommentInput | `comments-create-comment.feature` | CreateComment |
| InsertCommentRecord | `comments-create-comment.feature` | CreateComment |
| UpdatePostCommentCount | `comments-create-comment.feature` | CreateComment |
| ResolveCommentAccess | `comments-get-comment.feature` | GetComment |
| ResolveCommentPasswordProtection | `comments-get-comment.feature` | GetComment |
| FilterCommentResponseByContext | `comments-get-comment.feature` | GetComment |
| CheckListCommentsPermissions | `comments-list-comments.feature` | ListComments |
| ApplyCommentQueryFilters | `comments-list-comments.feature` | ListComments |
| BuildCommentPaginatedResponse | `comments-list-comments.feature` | ListComments |
| CheckUpdateCommentPermissions | `comments-update-comment.feature` | UpdateComment |
| ApplyCommentPartialUpdate | `comments-update-comment.feature` | UpdateComment |
| TrashComment | `comments-delete-comment.feature` | TrashComment |
| ForceDeleteComment | `comments-delete-comment.feature` | DeleteComment |
