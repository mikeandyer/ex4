# Event Storming: Post 領域服務

> 父層 ES：`specs/features/api-endpoint/posts/es.md`
>
> 本 ES 描述父層 Post Aggregate 所有 Command 與 Query 的內部系統流程（領域服務）。
> 每個 Domain Service 彼此獨立，不依賴其他 Domain Service 的執行結果。執行順序由 Orchestrator 負責編排。

## Actors

- **PostsController** [系統]: Posts REST API 控制器，負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requesterId`、`requesterRole`）連同業務參數一起委派給對應的 Domain Service 執行。

## Aggregates

### Post
> 定義於父層 ES（`specs/features/api-endpoint/posts/es.md`）。本 ES 不重新定義屬性，僅引用。

---

## Create Post 領域服務

> 描述父層 `CreatePost` Command 的內部系統流程，拆解為 5 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: requesterId, requesterRole, status, sticky, authorId, categories, tags
- **Description**:
  - What: 系統驗證請求者（`requesterId` / `requesterRole`）是否具備建立文章所需的各項權限：基礎建立權限、發布權限、指定他人為作者的權限、以及指派分類法的權限。
  - Why: 權限模型依據角色與操作類型組合判定，需在實際寫入前完成所有權限檢查，避免無權限操作產生髒資料。
  - When: PostsController 收到建立文章的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requesterId` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requesterRole` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 當 `status` 為 publish / private / future 時，`requesterRole` 必須為 Author 以上
  - 當 `sticky` 為 true 時，`requesterRole` 必須為 Editor 以上
  - 當 `authorId` 不等於 `requesterId` 時，`requesterRole` 必須為 Editor 以上
  - 當帶有 `categories` 或 `tags` 時，`requesterRole` 必須為 Author 以上
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: title, format, categories, tags, date, status, password, sticky
- **Description**:
  - What: 系統驗證建立文章的所有輸入參數，包含必填欄位、字元長度、enum 有效性、term ID 存在性、排程日期必填、以及互斥欄位檢查。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立文章請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - title 為必填，未提供時操作失敗（title is required）
  - title 不得超過 200 字元，超過時操作失敗（title must not exceed 200 characters）
  - format 必須為有效 enum（standard, aside, chat, gallery, link, image, quote, status, video, audio），無效時操作失敗（invalid post format）
  - categories 陣列中每個 term ID 必須存在，不存在時操作失敗（invalid term id）
  - tags 陣列中每個 term ID 必須存在，不存在時操作失敗（invalid term id）
  - 當 status 為 future 時，date 為必填，未提供時操作失敗（date is required for future status）
  - password 與 sticky 互斥，不可同時設定，否則操作失敗（password and sticky are mutually exclusive）
- 後置（狀態）:
  - 無

---

#### InsertPostRecord
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: title, content, excerpt, status, author, comment_status, ping_status, format, password, date, sticky
- **Description**:
  - What: 系統建立文章記錄，設定 post_type 為 post，套用預設值（status=draft, comment_status=open, ping_status=open, author=requesterId），並處理 sticky 設定。
  - Why: 這是建立文章流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將文章資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - post_type 應固定為 "post"
  - status 未指定時應預設為 "draft"
  - comment_status 未指定時應預設為 "open"
  - ping_status 未指定時應預設為 "open"
  - author 未指定時應預設為當前用戶
  - 指定 sticky 為 true 時，文章應被設為置頂
  - 指定 format 時，文章格式應設為指定值
  - 指定 password 時，文章的 content.protected 應為 true
  - 指定 date 與 status=future 時，文章應記錄排程日期

---

#### SetPostAssociations
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, categories, tags, featured_media, meta
- **Description**:
  - What: 系統為指定文章設定關聯資料：設定特色圖片、關聯 categories / tags、設定自訂中繼資料。
  - Why: 關聯資料（分類法、特色圖片、中繼資料）以文章 ID 為鍵關聯，需在文章記錄存在的前提下設定。此步驟與 UpdatePostAssociations 對稱。
  - When: 系統需設定文章的分類、標籤、特色圖片及中繼資料等關聯資料。

##### Rules
- 前置（狀態）:
  - 文章必須存在（postId 對應的文章記錄已存在）
- 前置（參數）:
  - categories 為選填，提供時每個 ID 必須對應已存在的分類
  - tags 為選填，提供時每個 ID 必須對應已存在的標籤
  - featured_media 為選填，提供時必須為有效的 attachment ID
- 後置（狀態）:
  - 指定 categories 時，文章應與所有指定分類建立關聯
  - 指定 tags 時，文章應與所有指定標籤建立關聯
  - 未指定 categories 時，文章不應有任何分類關聯
  - 未指定 tags 時，文章不應有任何標籤關聯
  - 可同時指定 categories 和 tags，文章應同時建立兩種關聯
  - 指定 featured_media 時，文章應設定特色圖片
  - 未指定 featured_media 時，featured_media 應為 0
  - 指定 meta 時，文章應設定對應的自訂中繼資料

---

#### GenerateUniqueSlug
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, title, slug（選填）
- **Description**:
  - What: 系統為文章生成唯一的 slug。若未提供自訂 slug，則從 title 自動生成（英文轉 kebab-case）；若 slug 與現有文章碰撞，自動加上 "-2" 後綴以確保唯一性。
  - Why: slug 作為文章的 URL 友善名稱必須唯一，系統需自動處理碰撞以確保所有文章都有可用的永久連結。
  - When: 系統需為文章生成或確認唯一 slug。

##### Rules
- 前置（狀態）:
  - 文章必須存在（postId 對應的文章記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未提供 slug 時，系統應從 title 自動生成 slug
  - 提供自訂 slug 時，文章的 slug 應為指定值
  - 自動生成的 slug 與現有文章碰撞時，應自動加上 "-2" 後綴
  - 自訂 slug 與現有文章碰撞時，應自動加上 "-2" 後綴
  - 生成的 slug 不得為空

---

## Get Post 領域服務

> 描述父層 `GetPost` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolvePostAccess
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統根據文章狀態、請求者身份（角色與是否為作者）、認證狀態，判定請求者是否有權存取該文章。
  - Why: 不同狀態的文章對不同角色有不同的可見性規則，需在回傳資料前先確認存取權限。
  - When: 系統需判定某用戶是否有權存取指定文章。

##### Rules
- 前置（狀態）:
  - 文章必須存在，否則操作失敗（post not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - status 為 PUBLISH 時，任何人（含未認證）皆可存取
  - status 為 DRAFT 時，僅作者本人或 Editor 以上可存取
  - status 為 PENDING 時，僅作者本人或 Editor 以上可存取
  - status 為 PRIVATE 時，僅 Editor 以上可存取（作者本人亦不可）
  - status 為 TRASH 時，僅作者本人或 Editor 以上可存取
  - status 為 FUTURE 時，僅作者本人或 Editor 以上可存取
  - 未認證用戶僅可存取 PUBLISH 狀態的文章
  - 無權存取時操作失敗（post not found）

---

#### ResolvePasswordProtection
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, providedPassword（nullable）, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統處理密碼保護文章的存取：驗證請求中的密碼是否正確，或請求者是否有權繞過密碼限制。
  - Why: 密碼保護文章需額外驗證密碼，但作者本人與 Editor 以上可繞過此限制。
  - When: 系統需判定某用戶是否可讀取密碼保護文章的內容。

##### Rules
- 前置（狀態）:
  - 文章必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章未設密碼時，直接允許存取
  - 提供正確密碼時，允許存取
  - 提供錯誤密碼時，操作失敗（incorrect password）
  - 未提供密碼時，操作失敗（password required）
  - 作者本人無需密碼即可存取
  - Editor 以上無需密碼即可存取

---

#### FilterResponseByContext
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postData, context, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏原始內容，edit 提供完整編輯資料，embed 僅回傳嵌入所需的精簡欄位。
  - When: 系統需依照請求的 context 決定文章回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - context 必須為 view、edit 或 embed 之一
  - edit context 需要 `requesterId` 為文章作者且 `requesterRole` 為 Author 以上，或 `requesterRole` 為 Editor 以上，否則操作失敗（authentication required 或 permission denied）
- 後置（狀態）:
  - view context 回傳 rendered 欄位，不包含 raw、password、generated_slug、permalink_template
  - view context 包含 date_gmt、modified_gmt、class_list 欄位
  - view context 的 guid 僅包含 rendered 欄位
  - edit context 回傳所有欄位，包含 raw、password、generated_slug、permalink_template、content.block_version
  - edit context 的 guid 包含 rendered 與 raw 欄位
  - embed context 僅回傳精簡欄位：id、date、slug、type、link、title（rendered）、excerpt（rendered + protected）、author、featured_media
  - embed context 不包含：content、comment_status、ping_status、sticky、format、meta、categories、tags、class_list、password、date_gmt、guid、modified、modified_gmt、status
  - view context 不包含 password 欄位

---

## List Posts 領域服務

> 描述父層 `ListPosts` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListVisibility
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: requesterId（nullable）, requesterRole（nullable）, requestedStatus（nullable）, context（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可查詢哪些文章狀態，並驗證 context 參數的使用權限。
  - Why: 不同角色對文章列表有不同的可見範圍，需在實際查詢前先確定允許的狀態集合，避免洩漏未授權的文章資料。edit context 亦需確保未認證用戶無法取得含有 raw 欄位的回應。
  - When: 系統需決定某用戶在列表查詢中可見的文章狀態範圍及 context 使用權限。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 context 為 edit，用戶必須已認證，否則操作失敗（authentication required）
- 後置（狀態）:
  - 未認證用戶的可見狀態僅包含 publish
  - Author 的可見狀態包含 publish 及自己的 draft、pending
  - Editor 以上的可見狀態包含所有狀態（publish、draft、pending、future、trash）
  - private 狀態需 `requesterRole` 為 Editor 以上
  - `requesterId` 為匿名時若指定篩選非 publish 狀態，操作失敗（authentication required）
  - `requesterRole` 為 Author 時若指定篩選他人的 draft/pending，結果不應包含他人的未發布文章

---

#### ApplyQueryFilters
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: visibleStatuses, author, author_exclude, after, before, modified_after, modified_before, categories, categories_exclude, tags, tags_exclude, tax_relation, sticky, search, search_columns, include, exclude, slug, format
- **Description**:
  - What: 系統將各種查詢參數套用至文章集合進行篩選，包含作者篩選（author/author_exclude）、日期範圍（after/before/modified_after/modified_before）、分類法篩選（categories/tags/categories_exclude/tags_exclude 配合 tax_relation AND/OR）、置頂篩選（sticky）、全文搜尋（search 配合 search_columns）、ID 篩選（include/exclude）、slug 篩選、文章格式篩選（format）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集，確保回傳的文章符合所有指定條件。
  - When: 系統需對文章集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 author 時，結果僅包含該作者的文章
  - 指定 author_exclude 時，結果排除該作者的文章
  - 指定 after 時，結果僅包含發布日期在該時間之後的文章
  - 指定 before 時，結果僅包含發布日期在該時間之前的文章
  - 指定 modified_after 時，結果僅包含修改日期在該時間之後的文章
  - 指定 modified_before 時，結果僅包含修改日期在該時間之前的文章
  - 指定 categories 時，結果僅包含關聯指定分類的文章
  - 指定 tags 時，結果僅包含關聯指定標籤的文章
  - 指定 categories_exclude 時，結果排除關聯指定分類的文章
  - 指定 tags_exclude 時，結果排除關聯指定標籤的文章
  - tax_relation 為 AND 時，文章必須同時符合所有分類法條件
  - tax_relation 為 OR 時，文章符合任一分類法條件即可
  - sticky 為 true 時，結果僅包含置頂文章
  - sticky 為 false 時，結果排除置頂文章
  - 指定 search 時，對 title、content、excerpt 進行全文搜尋
  - 指定 search_columns 時，僅搜尋指定的欄位（post_title / post_content / post_excerpt）
  - 指定 include 時，結果僅包含指定 ID 的文章
  - 指定 exclude 時，結果排除指定 ID 的文章
  - 指定 slug 時，結果僅包含指定 slug 的文章
  - 指定 format 時，結果僅包含指定文章格式的文章（可為陣列，篩選多種格式）

---

#### BuildPaginatedResponse
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postIds, page, per_page, offset, orderby, order, context
- **Description**:
  - What: 系統對文章 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每篇文章的回應欄位進行過濾。
  - Why: 文章列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。列表中每篇文章的欄位可見度依 context 決定，與 GetPost 一致。
  - When: 系統需對文章 ID 集合進行排序、分頁組裝，並依 context 過濾各文章的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - per_page 不得超過 100，否則操作失敗（per_page must not exceed 100）
  - orderby 為 relevance 時，必須同時提供 search 參數，否則操作失敗（orderby relevance requires search parameter）
- 後置（狀態）:
  - per_page 預設為 10
  - page 預設為 1
  - orderby 預設為 date，order 預設為 desc
  - 指定 offset 時，跳過前 N 筆後再依 per_page 取筆
  - orderby 為 include 時，結果依 include 陣列中的 ID 順序排列
  - orderby 為 date 時，依發布日期排序
  - orderby 為 title 時，依標題排序
  - orderby 為 id 時，依文章 ID 排序
  - orderby 為 slug 時，依 slug 排序
  - orderby 為 modified 時，依修改日期排序
  - orderby 為 author 時，依作者 ID 排序
  - orderby 為 parent 時，依父文章 ID 排序
  - orderby 為 include_slugs 時，依 slug 陣列中的順序排列
  - orderby 為 menu_order 時，依選單排序值排序
  - 回應應包含符合條件的文章總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - 當有下一頁時，回應應提供下一頁導覽資訊
  - 當有上一頁時，回應應提供上一頁導覽資訊
  - view context（預設）：每篇文章回傳 rendered 欄位，不含 raw、password、generated_slug、permalink_template
  - edit context：每篇文章回傳所有欄位含 raw、password、generated_slug、permalink_template
  - embed context：每篇文章僅回傳精簡欄位（id、date、slug、type、link、title rendered、excerpt rendered、author、featured_media）

---

## Update Post 領域服務

> 描述父層 `UpdatePost` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, requesterId, requesterRole, requestedStatus（nullable）, requestedAuthorId（nullable）, requestedSticky（nullable）
- **Description**:
  - What: 系統驗證請求者（`requesterId` / `requesterRole`）是否具備更新指定文章的權限：請求者必須為文章作者（Author 以上）或 Editor 以上；發布 / 私密 / 排程狀態變更需 Author 以上；指定他人為作者或變更 sticky 需 Editor 以上。
  - Why: 更新文章前必須確保請求者具備相應權限，避免未授權操作修改文章狀態。
  - When: PostsController 收到更新文章的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterId` 必須為文章作者且 `requesterRole` 為 Author 以上，或 `requesterRole` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 若 `requestedStatus` 為 publish / private / future，`requesterRole` 必須為 Author 以上
  - 若 `requestedAuthorId` 不等於 `requesterId`，`requesterRole` 必須為 Editor 以上
  - 若 `requestedSticky` 有指定，`requesterRole` 必須為 Editor 以上
- 後置（狀態）:
  - 無

---

#### ValidateUpdateInput
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, format（nullable）, categories（nullable）, tags（nullable）
- **Description**:
  - What: 系統驗證更新請求的輸入參數。檢查 format 是否為有效的枚舉值、categories/tags 中的 term ID 是否存在、文章是否存在。
  - Why: 確保輸入資料的有效性，防止無效資料寫入系統。驗證規則與建立文章相同。
  - When: 系統需驗證更新文章請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 文章必須存在，否則操作失敗（post not found）
- 前置（參數）:
  - format 必須為有效枚舉值（standard, aside, chat, gallery, link, image, quote, status, video, audio），否則操作失敗（invalid post format）
  - categories 陣列中每個 term ID 必須存在，否則操作失敗（invalid term id）
  - tags 陣列中每個 term ID 必須存在，否則操作失敗（invalid term id）
- 後置（狀態）:
  - 無

---

#### ApplyPartialUpdate
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, title（nullable）, content（nullable）, excerpt（nullable）, slug（nullable）, status（nullable）, password（nullable）, date（nullable）, author（nullable）, comment_status（nullable）, ping_status（nullable）
- **Description**:
  - What: 系統對文章執行部分更新（Partial Update），僅更新請求中提供的欄位，未提供的欄位保持不變。此操作會自動建立修訂版（revision），並更新 modified 時間戳。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位，減少請求負擔，避免意外覆蓋未修改的欄位。
  - When: 系統需對文章主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 文章必須存在（postId 對應的文章記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 系統自動建立一筆修訂版（revision）
  - modified 時間戳自動更新為當前時間

---

#### UpdatePostAssociations
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, format（nullable）, featured_media（nullable）, sticky（nullable）, categories（nullable）, tags（nullable）, meta（nullable）
- **Description**:
  - What: 系統更新文章的關聯資料，包括：設定文章格式、設定或移除特色圖片、設定或移除置頂、處理分類與標籤（使用取代語義——新陣列取代舊陣列）、更新自訂中繼資料。
  - Why: 文章的關聯資料（格式、特色圖片、置頂、分類法、中繼資料）以文章 ID 為鍵關聯，需針對各欄位分別更新，確保文章狀態的一致性。
  - When: 系統需更新文章的格式、置頂、分類、標籤、特色圖片或中繼資料等關聯資料。

##### Rules
- 前置（狀態）:
  - 文章必須存在（postId 對應的文章記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若提供 format，文章格式應更新為指定值
  - 若提供 featured_media，特色圖片應更新為指定的 attachment ID
  - 若提供 featured_media 為 0，應移除特色圖片
  - 若提供 categories，新陣列取代舊的分類關聯（取代語義，非追加）
  - 若提供 tags，新陣列取代舊的標籤關聯（取代語義，非追加）
  - 若提供空陣列 categories 或 tags，應移除所有對應的分類或標籤關聯
  - 若提供 meta，自訂中繼資料應更新為指定值
  - 若提供 sticky，置頂狀態應更新為指定值

---

## Delete Post 領域服務

> 描述父層 `DeletePost` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashPost、ForceDeletePost、RestorePost）。

### Commands

#### TrashPost
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, requesterId, requesterRole
- **Description**:
  - What: 系統將文章移至回收桶。文章狀態變更為 TRASH，原始狀態被記錄以供日後還原使用。
  - Why: 提供「軟刪除」機制，讓文章不會被立即永久移除，允許用戶在誤刪後還原。
  - When: 系統需將文章移至回收桶（軟刪除）。

##### Rules
- 前置（狀態）:
  - 文章必須存在，否則操作失敗（post not found）
  - 文章狀態不可為 TRASH，否則操作失敗（post already trashed）
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterId` 必須為文章作者且 `requesterRole` 為 Author 以上，或 `requesterRole` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章狀態應變更為 TRASH
  - 原始狀態應被記錄以供日後還原

---

#### ForceDeletePost
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, requesterId, requesterRole
- **Description**:
  - What: 系統永久刪除文章。移除文章本體、所有中繼資料（meta）、所有分類法關聯（categories、tags）、以及所有附屬的評論（comments）。
  - Why: 提供永久移除文章的能力，徹底清除文章及其所有關聯資料，釋放系統資源。
  - When: 系統需永久刪除文章及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 文章必須存在，否則操作失敗（post not found）
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterId` 必須為文章作者且 `requesterRole` 為 Author 以上，或 `requesterRole` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章應從資料庫中永久移除
  - 文章的所有中繼資料（meta）應一併移除
  - 文章的所有分類法關聯（categories、tags）應一併移除
  - 文章的所有附屬評論（comments）應一併移除

---

#### RestorePost
- **Actor**: PostsController
- **Aggregate**: Post
- **參數**: postId, requesterId, requesterRole
- **Description**:
  - What: 系統將回收桶中的文章還原。文章狀態從 TRASH 恢復為刪除前記錄的原始狀態。分類與標籤關聯在還原後保持不變。
  - Why: 允許用戶從回收桶中救回誤刪的文章，恢復至刪除前的狀態。
  - When: 系統需將回收桶中的文章還原為可編輯狀態。

##### Rules
- 前置（狀態）:
  - 文章必須存在，否則操作失敗（post not found）
  - 文章狀態必須為 TRASH，否則操作失敗（post is not in trash）
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterId` 必須為文章作者且 `requesterRole` 為 Author 以上，或 `requesterRole` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 文章狀態應恢復為刪除前記錄的原始狀態
  - 文章的分類與標籤關聯應保持不變
