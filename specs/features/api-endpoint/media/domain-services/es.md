# Event Storming: Media Domain Services

> 本 ES 探索的是 Media 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/media/` 下各 `.feature` 檔案。

---

## Actors

- **MediaController** [系統]: Media REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Media

> 媒體附件記錄，代表上傳至系統的檔案（圖片、影片、音訊、文件等）。媒體為 attachment 類型記錄，預設狀態為 `inherit`（公開可見）。支援回收桶（trash）與永久刪除。

| 屬性 | 說明 |
|------|------|
| `id` | 媒體的唯一識別碼，由系統自動產生 |
| `date` | 上傳時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 上傳時間（GMT，ISO 8601 格式） |
| `modified` | 最後修改時間（本地時間，ISO 8601 格式） |
| `modified_gmt` | 最後修改時間（GMT，ISO 8601 格式） |
| `slug` | URL 友善名稱，從檔案名稱自動生成，重複時加數字後綴 |
| `status` | 媒體狀態：`inherit`（公開）、`private`、`trash`（回收桶） |
| `type` | 記錄類型，固定為 `attachment` |
| `link` | 媒體的永久連結 |
| `title` | 媒體標題（含 raw 與 rendered） |
| `author` | 上傳者的用戶 ID |
| `comment_status` | 留言狀態：`open` / `closed` |
| `ping_status` | Pingback 狀態：`open` / `closed` |
| `alt_text` | 圖片替代文字 |
| `caption` | 說明文字（含 raw 與 rendered） |
| `description` | 詳細描述（含 raw 與 rendered） |
| `media_type` | 媒體大類：`image`、`video`、`audio`、`application` |
| `mime_type` | MIME 類型：如 `image/jpeg`、`video/mp4`、`audio/mpeg`、`application/pdf` |
| `media_details` | 媒體詳細資訊（圖片含 width、height、sizes、image_meta；影片含 filesize） |
| `source_url` | 原始檔案的完整 URL |
| `post` | 附加到的父文章 ID，未附加時為 0 |
| `meta` | 自訂中繼資料 |
| `guid` | 全域唯一識別碼 |

---

## Create Media 領域服務

> 描述父層 `CreateMedia` Command 的內部系統流程，拆解為 5 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `requester_id`, `requester_role`, `post`（選填）, `author`（選填）
- **Description**:
  - What: 系統驗證請求者是否具備上傳媒體的權限。需為已認證用戶且角色為 Author 以上。若指定附加到文章（`post`），需驗證文章存在且請求者有編輯權限。若指定他人為上傳者（`author`），需 Editor 以上角色。
  - Why: 媒體上傳需要 upload_files 能力（Author+），指定他人為上傳者需要更高權限，需在實際寫入前完成所有權限檢查。
  - When: MediaController 收到上傳媒體的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Author 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 若指定 `post`（附加到文章），該文章必須存在，否則操作失敗（post not found）
  - 若指定 `author` 不等於 `requester_id`，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `file`, `mime_type`, `file_size`
- **Description**:
  - What: 系統驗證上傳媒體的輸入參數：檔案為必填、MIME 類型必須在允許清單中、檔案大小不得超過系統限制。
  - Why: 確保上傳的檔案合法且安全，防止惡意檔案（如 .exe、.php）上傳至系統。
  - When: 系統需驗證上傳媒體請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 檔案為必填，未提供時操作失敗（file is required）
  - `mime_type` 必須在允許清單中（如 `image/jpeg`、`image/png`、`image/gif`、`image/webp`、`video/mp4`、`audio/mpeg`、`application/pdf` 等），不允許的類型（如 `application/x-msdownload`、`application/x-httpd-php`）操作失敗（file type not allowed）
  - 檔案大小不得超過系統上傳限制，否則操作失敗（file size exceeds the limit）
- 後置（狀態）:
  - 無

---

#### InsertMediaRecord
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `file`, `title`（選填）, `alt_text`（選填）, `caption`（選填）, `description`（選填）, `post`（選填）, `author`（選填）, `meta`（選填）
- **Description**:
  - What: 系統將檔案寫入儲存目錄，建立 attachment 類型記錄。`status` 設為 `inherit`。`author` 未指定時預設為請求者。`title` 未提供時自動從檔案名稱或 EXIF/IPTC 資訊填入。`alt_text` 儲存為中繼資料。
  - Why: 這是上傳媒體流程的核心寫入步驟，將檔案與中繼資料持久化至系統。
  - When: 系統需將媒體檔案與記錄持久化。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 Media 記錄建立並持久化
  - `id` 由系統自動產生
  - `type` 固定為 `attachment`
  - `status` 固定為 `inherit`
  - `author` 未指定時預設為請求者
  - `title` 未提供時自動從檔案名稱填入
  - `alt_text` 若提供，儲存為中繼資料
  - `caption` 若提供，設定為說明文字
  - `description` 若提供，設定為詳細描述
  - `post` 若提供，將媒體附加到指定文章
  - `meta` 若提供，設定自訂中繼資料
  - `source_url` 設為上傳檔案的完整 URL

---

#### GenerateMediaMetadata
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `file`
- **Description**:
  - What: 系統根據上傳的檔案類型產生對應的中繼資料。對於圖片，產生多種子尺寸（thumbnail、medium、large、full），萃取 EXIF/IPTC 資訊（aperture、camera 等），記錄 width、height、filesize。對於影片與音訊，記錄 filesize。
  - Why: 媒體的子尺寸與中繼資料是前端顯示與 SEO 的關鍵資訊，需在上傳時自動產生。
  - When: 系統需為新上傳的媒體產生尺寸與中繼資料。

##### Rules
- 前置（狀態）:
  - 媒體記錄必須已存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 圖片媒體：`media_details` 包含 `width`、`height`、`file`、`filesize`、`sizes`（含 thumbnail、medium、full）
  - 圖片媒體：每個子尺寸包含 `file`、`width`、`height`、`mime_type`、`source_url`
  - 影片/音訊媒體：`media_details` 包含 `filesize`
  - `media_type` 根據 MIME 類型自動設定（`image`、`video`、`audio`、`application`）

---

#### GenerateUniqueSlug
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `file_name`
- **Description**:
  - What: 系統從檔案名稱自動生成 slug。若 slug 與現有媒體碰撞，自動加上數字後綴（如 `-2`）以確保唯一性。
  - Why: slug 作為媒體的 URL 友善名稱必須唯一，系統需自動處理碰撞。
  - When: 系統需為媒體生成唯一 slug。

##### Rules
- 前置（狀態）:
  - 媒體記錄必須已存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - slug 從檔案名稱自動生成
  - slug 與現有媒體碰撞時，自動加上 `-2` 後綴
  - 生成的 slug 不得為空

---

## Get Media 領域服務

> 描述父層 `GetMedia` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveMediaAccess
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據媒體狀態、請求者身份（角色與是否為上傳者）、認證狀態，判定請求者是否有權存取該媒體。
  - Why: 不同狀態的媒體對不同角色有不同的可見性規則。公開媒體（inherit）任何人可查看；trash 狀態僅上傳者或 Editor 以上可查看；其他角色看到的是「資源不存在」以避免資訊洩漏。
  - When: 系統需判定某用戶是否有權存取指定媒體。

##### Rules
- 前置（狀態）:
  - 媒體必須存在，否則操作失敗（media not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `status` 為 `inherit` 時，任何人（含未認證）皆可存取
  - `status` 為 `trash` 時，僅上傳者本人或 Editor 以上可存取
  - `status` 為 `trash` 時，其他 Author 或未認證用戶存取時操作失敗（media not found）
  - 無權存取時操作失敗（media not found），而非權限拒絕，以避免資訊洩漏

---

#### FilterMediaResponseByContext
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_data`, `context`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據 `context` 參數（view / edit / embed）過濾回應欄位。`edit` context 需要認證且有編輯權限。
  - Why: 不同使用情境需要不同的欄位範圍。view 隱藏 raw 欄位，edit 提供完整含 raw 欄位，embed 僅回傳精簡欄位。
  - When: 系統需依照請求的 context 決定媒體回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
  - `edit` context 需要 `requester_id` 為已認證用戶，否則操作失敗（authentication required）
  - `edit` context 需要 `requester_id` 為上傳者本人或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - `view` context 回傳 rendered 欄位，不含 raw（title rendered、caption rendered、description rendered）
  - `edit` context 回傳所有欄位含 raw（title raw/rendered、caption raw/rendered、description raw/rendered）
  - `embed` context 僅回傳精簡欄位：`id`、`date`、`slug`、`type`、`link`、`title`、`author`、`alt_text`、`caption`、`media_type`、`mime_type`、`media_details`、`source_url`
  - `embed` context 不包含 `description`、`comment_status`

---

## List Media 領域服務

> 描述父層 `ListMedia` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListVisibility
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `requested_status`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可查詢哪些媒體狀態，並驗證 context 參數的使用權限。
  - Why: 不同角色對媒體列表有不同的可見範圍。未認證用戶僅可查看公開媒體。trash 狀態需認證。edit context 需認證與編輯權限。
  - When: 系統需決定某用戶在列表查詢中可見的媒體狀態範圍及 context 使用權限。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 `edit`，用戶必須已認證，否則操作失敗（authentication required）
  - 若 `requested_status` 為 `trash`，用戶必須已認證，否則操作失敗（authentication required）
- 後置（狀態）:
  - 未認證用戶的可見狀態僅包含 `inherit`
  - Author 可篩選 `trash` 狀態但僅見自己的媒體
  - Editor 以上可見所有狀態的所有媒體
  - Author 使用 `edit` context 僅回傳自己的媒體
  - Editor 以上使用 `edit` context 可回傳所有媒體

---

#### ApplyMediaQueryFilters
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_type`, `mime_type`, `author`, `author_exclude`, `search`, `after`, `before`, `include`, `exclude`, `parent`, `slug`, `status`
- **Description**:
  - What: 系統將各種查詢參數套用至媒體集合進行篩選，包含媒體類型篩選（media_type）、MIME 類型篩選（mime_type）、作者篩選（author/author_exclude）、全文搜尋（search）、日期範圍（after/before）、ID 篩選（include/exclude）、附加文章篩選（parent）、slug 篩選、狀態篩選（status）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對媒體集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `media_type` 若提供，限 `image` / `audio` / `video` / `application`
  - `status` 若提供，限 `inherit` / `private` / `trash`
- 後置（狀態）:
  - 指定 `media_type` 時，結果僅包含該大類的媒體
  - 指定 `mime_type` 時，結果僅包含該 MIME 類型的媒體
  - 指定 `author` 時，結果僅包含該上傳者的媒體
  - 指定 `author_exclude` 時，結果排除該上傳者的媒體
  - 指定 `search` 時，對標題與檔案名稱進行搜尋
  - 指定 `after` 時，結果僅包含上傳日期在該時間之後的媒體
  - 指定 `before` 時，結果僅包含上傳日期在該時間之前的媒體
  - 可組合 `after` 與 `before` 篩選日期範圍
  - 指定 `include` 時，結果僅包含指定 ID 的媒體
  - 指定 `exclude` 時，結果排除指定 ID 的媒體
  - 指定 `parent` 時，結果僅包含附加到指定文章的媒體
  - `parent` 為 0 時，結果僅包含未附加到任何文章的媒體
  - 指定 `slug` 時，結果僅包含指定 slug 的媒體

---

#### BuildMediaPaginatedResponse
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_ids`, `page`, `per_page`, `offset`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對媒體 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每筆媒體的回應欄位進行過濾。
  - Why: 媒體列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。
  - When: 系統需對媒體 ID 集合進行排序、分頁組裝，並依 context 過濾各媒體的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 `date`，`order` 預設為 `desc`
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - `orderby` 為 `date` 時，依上傳日期排序
  - `orderby` 為 `title` 時，依標題排序
  - `orderby` 為 `id` 時，依媒體 ID 排序
  - `orderby` 為 `modified` 時，依修改日期排序
  - `orderby` 為 `slug` 時，依 slug 排序
  - `orderby` 為 `include` 時，結果依 include 陣列中的 ID 順序排列
  - `orderby` 為 `author` 時，依作者 ID 排序
  - `orderby` 為 `parent` 時，依附加文章 ID 排序
  - 回應包含符合條件的媒體總筆數
  - 回應包含總頁數（= ceil(total / per_page)）
  - 列表中每筆媒體的欄位可見度依 context 決定，規則與 GetMedia 一致

---

## Update Media 領域服務

> 描述父層 `UpdateMedia` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `requester_id`, `requester_role`, `requested_author`（nullable）
- **Description**:
  - What: 系統驗證請求者是否具備更新指定媒體的權限。請求者必須為上傳者本人（Author 以上）或 Editor 以上。若變更 `author` 為他人，需 Editor 以上角色。
  - Why: 更新媒體前必須確保請求者具備相應權限，避免未授權操作修改媒體資料。
  - When: MediaController 收到更新媒體的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 媒體必須存在，否則操作失敗（media not found）
  - `requester_id` 必須為上傳者本人且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 若 `requested_author` 不等於 `requester_id`，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ApplyMediaPartialUpdate
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `title`（nullable）, `alt_text`（nullable）, `caption`（nullable）, `description`（nullable）, `post`（nullable）, `comment_status`（nullable）, `ping_status`（nullable）, `slug`（nullable）, `author`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統對媒體執行部分更新。僅更新請求中提供的欄位，未提供的欄位保持不變。可更新：標題、替代文字、說明文字、描述、附加文章、留言狀態、ping 狀態、slug、作者、自訂中繼資料。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位。
  - When: 系統需對媒體主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 媒體必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - `title` 若提供，標題應更新為新值
  - `alt_text` 若提供，替代文字應更新為新值（空字串可清除）
  - `caption` 若提供，說明文字應更新為新值
  - `description` 若提供，詳細描述應更新為新值
  - `post` 若提供，媒體附加到指定文章；設為 0 時從文章分離
  - `comment_status` 若提供，留言狀態應更新（`open` / `closed`）
  - `ping_status` 若提供，ping 狀態應更新（`open` / `closed`）
  - `slug` 若提供，slug 應更新為新值
  - `author` 若提供，上傳者應變更為指定用戶
  - `meta` 若提供，自訂中繼資料應更新為指定值
  - `modified` / `modified_gmt` 自動更新為當前時間

---

#### UpdateMediaMetadata
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `alt_text`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統更新媒體的中繼資料。`alt_text` 儲存為專用中繼資料欄位，`meta` 為自訂中繼資料。
  - Why: `alt_text` 與自訂 `meta` 以中繼資料形式儲存，需獨立於主體記錄更新。
  - When: 系統需更新媒體的替代文字或自訂中繼資料。

##### Rules
- 前置（狀態）:
  - 媒體必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `alt_text` 若提供，更新對應的中繼資料記錄
  - `meta` 若提供，更新對應的自訂中繼資料記錄

---

## Delete Media 領域服務

> 描述父層 `DeleteMedia` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashMedia、ForceDeleteMedia）。

### Commands

#### CheckDeletePermissions
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定媒體的權限。請求者必須為上傳者本人（Author 以上）或 Editor 以上。
  - Why: 刪除媒體前必須確保請求者具備相應權限，避免未授權操作刪除他人的媒體。
  - When: MediaController 收到刪除媒體的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 媒體必須存在，否則操作失敗（media not found）
  - `requester_id` 必須為上傳者本人且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### TrashMedia
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`
- **Description**:
  - What: 系統將媒體移至回收桶。媒體狀態變更為 `trash`。回收桶中的媒體仍可被上傳者或 Editor 以上查詢。
  - Why: 提供「軟刪除」機制，讓媒體不會被立即永久移除，允許用戶在誤刪後查看或還原。
  - When: 系統需將媒體移至回收桶（預設刪除行為，未帶 force=true 時觸發）。

##### Rules
- 前置（狀態）:
  - 媒體必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 媒體狀態應變更為 `trash`
  - 實體檔案不受影響（仍保留在磁碟上）
  - 回收桶中的媒體仍可被上傳者或 Editor 以上查詢

---

#### ForceDeleteMedia
- **Actor**: MediaController
- **Aggregate**: Media
- **參數**: `media_id`
- **Description**:
  - What: 系統永久刪除媒體。移除媒體記錄、所有關聯的中繼資料、以及磁碟上的實體檔案（原檔與所有子尺寸）。父文章（若有附加）不受影響。
  - Why: 提供永久移除媒體的能力，徹底清除媒體及其所有關聯資料與實體檔案，釋放系統資源。
  - When: 系統需永久刪除媒體及其所有關聯資料（帶 force=true 時觸發）。

##### Rules
- 前置（狀態）:
  - 媒體必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 媒體記錄從資料庫中永久刪除
  - 媒體的所有中繼資料一併移除
  - 磁碟上的實體檔案（原檔與所有子尺寸，如 thumbnail、medium、large）一併刪除
  - 父文章（若有附加）不受影響
  - 刪除後以相同 ID 查詢，視為資源不存在

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreatePermissions, ValidateCreateInput, InsertMediaRecord, GenerateMediaMetadata, GenerateUniqueSlug | `media-create-media.feature` | POST `/wp/v2/media` |
| ResolveMediaAccess, FilterMediaResponseByContext | `media-get-media.feature` | GET `/wp/v2/media/{id}` |
| ResolveListVisibility, ApplyMediaQueryFilters, BuildMediaPaginatedResponse | `media-list-media.feature` | GET `/wp/v2/media` |
| CheckUpdatePermissions, ApplyMediaPartialUpdate, UpdateMediaMetadata | `media-update-media.feature` | PUT/PATCH `/wp/v2/media/{id}` |
| CheckDeletePermissions, TrashMedia | `media-delete-media.feature` | DELETE `/wp/v2/media/{id}` |
| CheckDeletePermissions, ForceDeleteMedia | `media-delete-media.feature` | DELETE `/wp/v2/media/{id}?force=true` |
