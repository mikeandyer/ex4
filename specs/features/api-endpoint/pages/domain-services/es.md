# Event Storming: Page 領域服務

> 本 ES 探索的是 Page Aggregate 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/pages/` 下各 `.feature` 檔案。
> Pages 為階層式（hierarchical）post type，支援 parent、menu_order、template，但不支援 format、sticky、categories、tags。

---

## Actors

- **PagesController** [系統]: Pages REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Page
> 網站靜態頁面，代表一個具有固定內容的發布單元。頁面為階層式結構，可設定父子關係（parent）與選單排序（menu_order），並可套用佈景主題模板（template）。頁面不支援文章格式（format）、置頂（sticky）、分類（categories）或標籤（tags）。

| 屬性 | 說明 |
|------|------|
| `id` | 頁面唯一識別碼，由系統自動產生 |
| `title` | 頁面標題（物件格式，含 rendered / raw） |
| `content` | 頁面內容（物件格式，含 rendered / raw / protected / block_version） |
| `excerpt` | 頁面摘要（物件格式，含 rendered / raw / protected） |
| `author` | 建立此頁面的用戶 ID |
| `date` | 發布時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 發布時間（GMT，ISO 8601 格式） |
| `modified` | 最後修改時間（本地時間，ISO 8601 格式） |
| `modified_gmt` | 最後修改時間（GMT，ISO 8601 格式） |
| `slug` | URL 友善名稱，全站唯一 |
| `status` | 頁面狀態（draft / publish / pending / private / trash / future） |
| `type` | 固定為 page |
| `link` | 頁面前台 URL |
| `guid` | 全域唯一識別碼（物件格式，含 rendered / raw） |
| `password` | 頁面密碼（空字串表示無密碼保護） |
| `parent` | 父頁面 ID（0 表示頂層頁面） |
| `menu_order` | 選單排序值（整數，預設 0） |
| `template` | 頁面模板名稱（空字串表示預設模板） |
| `comment_status` | 留言狀態（open / closed） |
| `ping_status` | Pingback 狀態（open / closed） |
| `featured_media` | 特色圖片 attachment ID（0 表示無） |
| `meta` | 自訂中繼資料 |

---

## Create Page 領域服務

> 描述父層 `CreatePage` Command 的內部系統流程，拆解為 5 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `requester_id`, `requester_role`, `status`, `author_id`
- **Description**:
  - What: 系統驗證請求者是否具備建立頁面所需的各項權限：基礎建立權限（Contributor 以上）、發布權限（Author 以上可設定 publish / private / future）、指定他人為作者的權限（Editor 以上）。
  - Why: 權限模型依據角色與操作類型組合判定，需在實際寫入前完成所有權限檢查，避免無權限操作產生髒資料。
  - When: PagesController 收到建立頁面的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 當 `status` 為 publish / private / future 時，`requester_role` 必須為 Author 以上，否則操作失敗（permission denied）
  - 當 `author_id` 不等於 `requester_id` 時，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `title`, `date`, `status`, `parent`, `template`
- **Description**:
  - What: 系統驗證建立頁面的所有輸入參數，包含必填欄位（title）、字元長度限制、排程日期必填、父頁面存在性、模板有效性。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立頁面請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `title` 為必填，未提供時操作失敗（title is required）
  - `title` 不得超過 200 字元，超過時操作失敗（title must not exceed 200 characters）
  - 當 `status` 為 future 時，`date` 為必填，未提供時操作失敗（date is required for future status）
  - 當提供 `parent` 時，該頁面 ID 必須存在，不存在時操作失敗（parent page not found）
  - 當提供 `template` 時，必須為佈景主題中已註冊的模板名稱，無效時操作失敗（invalid page template）
- 後置（狀態）:
  - 無

---

#### InsertPageRecord
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `title`, `content`, `excerpt`, `status`, `author`, `comment_status`, `ping_status`, `password`, `date`, `parent`, `menu_order`, `template`
- **Description**:
  - What: 系統建立頁面記錄，設定 type 為 page，套用預設值（status=draft, comment_status=open, ping_status=open, parent=0, menu_order=0, author=requester_id），並處理密碼保護與排程設定。
  - Why: 這是建立頁面流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將頁面資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - type 應固定為 "page"
  - `status` 未指定時應預設為 "draft"
  - `comment_status` 未指定時應預設為 "open"
  - `ping_status` 未指定時應預設為 "open"
  - `author` 未指定時應預設為當前用戶
  - `parent` 未指定時應預設為 0（頂層頁面）
  - `menu_order` 未指定時應預設為 0
  - 指定 `password` 時，頁面的 content.protected 應為 true
  - 指定 `date` 與 status=future 時，頁面應記錄排程日期
  - 指定 `parent` 時，頁面應與該父頁面建立階層關係
  - 指定 `menu_order` 時，頁面的選單排序值應設為指定值
  - 指定 `template` 時，頁面應套用指定的佈景主題模板

---

#### SetPageAssociations
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `featured_media`, `meta`
- **Description**:
  - What: 系統為指定頁面設定關聯資料：設定特色圖片、設定自訂中繼資料。
  - Why: 關聯資料（特色圖片、中繼資料）以頁面 ID 為鍵關聯，需在頁面記錄存在的前提下設定。頁面不支援 categories、tags、sticky、format。
  - When: 系統需設定頁面的特色圖片及中繼資料等關聯資料。

##### Rules
- 前置（狀態）:
  - 頁面必須存在（`page_id` 對應的頁面記錄已存在）
- 前置（參數）:
  - `featured_media` 為選填，提供時必須為有效的 attachment ID
- 後置（狀態）:
  - 指定 `featured_media` 時，頁面應設定特色圖片
  - 未指定 `featured_media` 時，featured_media 應為 0
  - 指定 `meta` 時，頁面應設定對應的自訂中繼資料

---

#### GenerateUniqueSlug
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `title`, `slug`（選填）
- **Description**:
  - What: 系統為頁面生成唯一的 slug。若未提供自訂 slug，則從 title 自動生成；若 slug 與現有頁面碰撞，自動加上 "-2" 後綴以確保唯一性。
  - Why: slug 作為頁面的 URL 友善名稱必須唯一，系統需自動處理碰撞以確保所有頁面都有可用的永久連結。
  - When: 系統需為頁面生成或確認唯一 slug。

##### Rules
- 前置（狀態）:
  - 頁面必須存在（`page_id` 對應的頁面記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未提供 slug 時，系統應從 title 自動生成 slug
  - 提供自訂 slug 時，頁面的 slug 應為指定值
  - 自動生成的 slug 與現有頁面碰撞時，應自動加上 "-2" 後綴
  - 自訂 slug 與現有頁面碰撞時，應自動加上 "-2" 後綴
  - 生成的 slug 不得為空

---

## Get Page 領域服務

> 描述父層 `GetPage` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolvePageAccess
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據頁面狀態、請求者身份（角色與是否為作者）、認證狀態，判定請求者是否有權存取該頁面。
  - Why: 不同狀態的頁面對不同角色有不同的可見性規則，需在回傳資料前先確認存取權限。
  - When: 系統需判定某用戶是否有權存取指定頁面。

##### Rules
- 前置（狀態）:
  - 頁面必須存在，否則操作失敗（page not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - status 為 PUBLISH 時，任何人（含未認證）皆可存取
  - status 為 DRAFT 時，僅作者本人或 Editor 以上可存取
  - status 為 PENDING 時，僅作者本人或 Editor 以上可存取
  - status 為 PRIVATE 時，僅 Editor 以上可存取（作者本人亦不可）
  - status 為 TRASH 時，僅作者本人或 Editor 以上可存取
  - status 為 FUTURE 時，僅作者本人或 Editor 以上可存取
  - 未認證用戶僅可存取 PUBLISH 狀態的頁面
  - 無權存取時操作失敗（page not found）

---

#### ResolvePasswordProtection
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `provided_password`（nullable）, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統處理密碼保護頁面的存取：驗證請求中的密碼是否正確，或請求者是否有權繞過密碼限制。
  - Why: 密碼保護頁面需額外驗證密碼，但作者本人與 Editor 以上可繞過此限制。
  - When: 系統需判定某用戶是否可讀取密碼保護頁面的內容。

##### Rules
- 前置（狀態）:
  - 頁面必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 頁面未設密碼時，直接允許存取
  - 提供正確密碼時，允許存取
  - 提供錯誤密碼時，操作失敗（incorrect password）
  - 未提供密碼時，操作失敗（password required）
  - 作者本人無需密碼即可存取
  - Editor 以上無需密碼即可存取

---

#### FilterPageResponseByContext
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_data`, `context`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾頁面的回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏原始內容，edit 提供完整編輯資料，embed 僅回傳嵌入所需的精簡欄位。
  - When: 系統需依照請求的 context 決定頁面回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
  - edit context 需要 `requester_id` 為頁面作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（authentication required 或 permission denied）
- 後置（狀態）:
  - view context（預設）：回傳 rendered 欄位，不包含 raw、password、generated_slug、permalink_template
  - view context 包含 id、date、date_gmt、modified、modified_gmt、slug、status、type、link、title（rendered）、content（rendered + protected）、excerpt（rendered + protected）、author、featured_media、comment_status、ping_status、parent、menu_order、template、meta、guid（rendered）
  - edit context：回傳所有欄位，包含 raw、password、generated_slug、permalink_template、content.block_version
  - edit context 的 guid 包含 rendered 與 raw 欄位
  - embed context：僅回傳精簡欄位 — id、date、slug、type、link、title（rendered）、excerpt（rendered + protected）、author、featured_media
  - embed context 不包含：content、comment_status、ping_status、parent、menu_order、template、meta、password、date_gmt、guid、modified、modified_gmt、status

---

## List Pages 領域服務

> 描述父層 `ListPages` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListVisibility
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `requested_status`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可查詢哪些頁面狀態，並驗證 context 參數的使用權限。
  - Why: 不同角色對頁面列表有不同的可見範圍，需在實際查詢前先確定允許的狀態集合，避免洩漏未授權的頁面資料。
  - When: 系統需決定某用戶在列表查詢中可見的頁面狀態範圍及 context 使用權限。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 edit，用戶必須已認證，否則操作失敗（authentication required）
- 後置（狀態）:
  - 未認證用戶的可見狀態僅包含 publish
  - Author 的可見狀態包含 publish 及自己的 draft、pending
  - Editor 以上的可見狀態包含所有狀態（publish、draft、pending、future、trash）
  - private 狀態需 `requester_role` 為 Editor 以上
  - `requester_id` 為匿名時若指定篩選非 publish 狀態，操作失敗（authentication required）
  - `requester_role` 為 Author 時若指定篩選他人的 draft/pending，結果不應包含他人的未發布頁面

---

#### ApplyPageQueryFilters
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `visible_statuses`, `author`, `author_exclude`, `after`, `before`, `modified_after`, `modified_before`, `search`, `search_columns`, `include`, `exclude`, `slug`, `parent`, `parent_exclude`
- **Description**:
  - What: 系統將各種查詢參數套用至頁面集合進行篩選，包含作者篩選（author/author_exclude）、日期範圍（after/before/modified_after/modified_before）、全文搜尋（search 配合 search_columns）、ID 篩選（include/exclude）、slug 篩選、父頁面篩選（parent/parent_exclude）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集，確保回傳的頁面符合所有指定條件。
  - When: 系統需對頁面集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 `author` 時，結果僅包含該作者的頁面
  - 指定 `author_exclude` 時，結果排除該作者的頁面
  - 指定 `after` 時，結果僅包含發布日期在該時間之後的頁面
  - 指定 `before` 時，結果僅包含發布日期在該時間之前的頁面
  - 指定 `modified_after` 時，結果僅包含修改日期在該時間之後的頁面
  - 指定 `modified_before` 時，結果僅包含修改日期在該時間之前的頁面
  - 指定 `search` 時，對 title、content、excerpt 進行全文搜尋
  - 指定 `search_columns` 時，僅搜尋指定的欄位（title / content / excerpt）
  - 指定 `include` 時，結果僅包含指定 ID 的頁面
  - 指定 `exclude` 時，結果排除指定 ID 的頁面
  - 指定 `slug` 時，結果僅包含指定 slug 的頁面
  - 指定 `parent` 時，結果僅包含該父頁面的直接子頁面（`[0]` 表示頂層頁面）
  - 指定 `parent_exclude` 時，結果排除該父頁面的直接子頁面

---

#### BuildPaginatedPageResponse
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_ids`, `page`, `per_page`, `offset`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對頁面 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每個頁面的回應欄位進行過濾。
  - Why: 頁面列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。列表中每個頁面的欄位可見度依 context 決定，與 GetPage 一致。
  - When: 系統需對頁面 ID 集合進行排序、分頁組裝，並依 context 過濾各頁面的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
  - `orderby` 為 relevance 時，必須同時提供 search 參數，否則操作失敗（orderby relevance requires search parameter）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 date，`order` 預設為 desc
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - `orderby` 為 include 時，結果依 include 陣列中的 ID 順序排列
  - `orderby` 為 date 時，依發布日期排序
  - `orderby` 為 title 時，依標題排序
  - `orderby` 為 id 時，依頁面 ID 排序
  - `orderby` 為 slug 時，依 slug 排序
  - `orderby` 為 modified 時，依修改日期排序
  - `orderby` 為 author 時，依作者 ID 排序
  - `orderby` 為 parent 時，依父頁面 ID 排序
  - `orderby` 為 menu_order 時，依選單排序值排序
  - 回應應包含符合條件的頁面總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - 當有下一頁時，回應應提供下一頁導覽資訊
  - 當有上一頁時，回應應提供上一頁導覽資訊
  - view context（預設）：每個頁面回傳 rendered 欄位，不含 raw、password、generated_slug、permalink_template
  - edit context：每個頁面回傳所有欄位含 raw、password、generated_slug、permalink_template
  - embed context：每個頁面僅回傳精簡欄位（id、date、slug、type、link、title rendered、excerpt rendered、author、featured_media）

---

## Update Page 領域服務

> 描述父層 `UpdatePage` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `requester_id`, `requester_role`, `requested_status`（nullable）, `requested_author_id`（nullable）
- **Description**:
  - What: 系統驗證請求者是否具備更新指定頁面的權限：請求者必須為頁面作者（Author 以上）或 Editor 以上；發布 / 私密 / 排程狀態變更需 Author 以上；指定他人為作者需 Editor 以上。
  - Why: 更新頁面前必須確保請求者具備相應權限，避免未授權操作修改頁面狀態。
  - When: PagesController 收到更新頁面的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 頁面必須存在，否則操作失敗（page not found）
  - `requester_id` 必須為頁面作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 若 `requested_status` 為 publish / private / future，`requester_role` 必須為 Author 以上，否則操作失敗（permission denied）
  - 若 `requested_author_id` 不等於 `requester_id`，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ValidateUpdateInput
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `parent`（nullable）, `template`（nullable）
- **Description**:
  - What: 系統驗證更新請求的輸入參數。檢查頁面是否存在、parent 是否合法（不可為自身、必須存在）、template 是否為有效的佈景主題模板。
  - Why: 確保輸入資料的有效性，防止無效資料寫入系統。
  - When: 系統需驗證更新頁面請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 頁面必須存在，否則操作失敗（page not found）
- 前置（參數）:
  - `parent` 不可設為頁面自身的 ID，否則操作失敗（page cannot be its own parent）
  - `parent` 若指向不存在的頁面，操作失敗（parent page not found）
  - `template` 必須為佈景主題中已註冊的模板名稱，否則操作失敗（invalid page template）
- 後置（狀態）:
  - 無

---

#### ApplyPartialPageUpdate
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `title`（nullable）, `content`（nullable）, `excerpt`（nullable）, `slug`（nullable）, `status`（nullable）, `password`（nullable）, `date`（nullable）, `author`（nullable）, `comment_status`（nullable）, `ping_status`（nullable）, `parent`（nullable）, `menu_order`（nullable）, `template`（nullable）
- **Description**:
  - What: 系統對頁面執行部分更新（Partial Update），僅更新請求中提供的欄位，未提供的欄位保持不變。此操作會自動建立修訂版（revision），並更新 modified 時間戳。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位，減少請求負擔，避免意外覆蓋未修改的欄位。
  - When: 系統需對頁面主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 頁面必須存在（`page_id` 對應的頁面記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 系統自動建立一筆修訂版（revision）
  - `modified` 時間戳自動更新為當前時間
  - 可變更 `parent`（從頂層移到子層、或從子層提升到頂層 parent=0）
  - 可變更 `menu_order`
  - 可新增或移除密碼保護（傳入空字串可移除密碼）

---

#### UpdatePageAssociations
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `featured_media`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統更新頁面的關聯資料，包括：設定或移除特色圖片、更新自訂中繼資料。
  - Why: 頁面的關聯資料（特色圖片、中繼資料）以頁面 ID 為鍵關聯，需針對各欄位分別更新，確保頁面狀態的一致性。
  - When: 系統需更新頁面的特色圖片或中繼資料等關聯資料。

##### Rules
- 前置（狀態）:
  - 頁面必須存在（`page_id` 對應的頁面記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若提供 `featured_media`，特色圖片應更新為指定的 attachment ID
  - 若提供 `featured_media` 為 0，應移除特色圖片
  - 若提供 `meta`，自訂中繼資料應更新為指定值

---

## Delete Page 領域服務

> 描述父層 `DeletePage` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashPage、ForceDeletePage、RestorePage）。

### Commands

#### TrashPage
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將頁面移至回收桶。頁面狀態變更為 TRASH，原始狀態被記錄以供日後還原使用。
  - Why: 提供「軟刪除」機制，讓頁面不會被立即永久移除，允許用戶在誤刪後還原。
  - When: 系統需將頁面移至回收桶（軟刪除）。

##### Rules
- 前置（狀態）:
  - 頁面必須存在，否則操作失敗（page not found）
  - 頁面狀態不可為 TRASH，否則操作失敗（page already trashed）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_id` 必須為頁面作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 頁面狀態應變更為 TRASH
  - 原始狀態應被記錄以供日後還原

---

#### ForceDeletePage
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統永久刪除頁面。移除頁面本體、所有中繼資料（meta）、以及所有附屬的評論（comments）。永久刪除父頁面時，其子頁面的 parent 會被設為 0（提升為頂層頁面）。
  - Why: 提供永久移除頁面的能力，徹底清除頁面及其所有關聯資料，釋放系統資源。
  - When: 系統需永久刪除頁面及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 頁面必須存在，否則操作失敗（page not found）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_id` 必須為頁面作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 頁面應從資料庫中永久移除
  - 頁面的所有中繼資料（meta）應一併移除
  - 頁面的所有附屬評論（comments）應一併移除
  - 子頁面的 parent 應被設為 0（提升為頂層頁面）

---

#### RestorePage
- **Actor**: PagesController
- **Aggregate**: Page
- **參數**: `page_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將回收桶中的頁面還原。頁面狀態從 TRASH 恢復為刪除前記錄的原始狀態。父頁面階層關係在還原後保持不變。
  - Why: 允許用戶從回收桶中救回誤刪的頁面，恢復至刪除前的狀態。
  - When: 系統需將回收桶中的頁面還原為可編輯狀態。

##### Rules
- 前置（狀態）:
  - 頁面必須存在，否則操作失敗（page not found）
  - 頁面狀態必須為 TRASH，否則操作失敗（page is not in trash）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_id` 必須為頁面作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 頁面狀態應恢復為刪除前記錄的原始狀態
  - 頁面的父頁面階層關係應保持不變
