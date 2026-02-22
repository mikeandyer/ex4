# Event Storming: Block 領域服務

> 父層 ES：`specs/features/api-endpoint/blocks/es.md`
>
> 本 ES 描述父層 Block Aggregate 所有 Command 與 Query 的內部系統流程（領域服務）。
> 每個 Domain Service 彼此獨立，不依賴其他 Domain Service 的執行結果。執行順序由 Orchestrator 負責編排。

## Actors

- **BlocksController** [系統]: Blocks REST API 控制器，負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requesterId`、`requesterRole`）連同業務參數一起委派給對應的 Domain Service 執行。

## Aggregates

### Block
> 定義於父層 ES（`specs/features/api-endpoint/blocks/es.md`）。本 ES 不重新定義屬性，僅引用。

---

## Create Block 領域服務

> 描述父層 `CreateBlock` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: requesterId, requesterRole
- **Description**:
  - What: 系統驗證請求者（`requesterId` / `requesterRole`）是否具備建立區塊所需的權限。區塊操作僅限 Editor 以上角色。
  - Why: 區塊（可重複使用區塊）為全站共用資源，權限門檻較一般文章高，需在實際寫入前完成權限檢查，避免無權限操作產生髒資料。
  - When: BlocksController 收到建立區塊的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requesterId` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requesterRole` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: title, status, date
- **Description**:
  - What: 系統驗證建立區塊的所有輸入參數，包含必填欄位（title）、狀態有效性、以及排程日期檢查。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立區塊請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - title 為必填，未提供時操作失敗（title is required）
  - status 若提供，必須為有效值（draft, publish, pending, private, future），無效時操作失敗（invalid block status）
  - 當 status 為 future 時，date 為必填且必須為未來日期
- 後置（狀態）:
  - 無

---

#### InsertBlockRecord
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: title, content, status, password, date, meta
- **Description**:
  - What: 系統建立區塊記錄，設定 type 為 wp_block，套用預設值（status=draft, author=requesterId），並處理密碼保護與自訂中繼資料設定。
  - Why: 這是建立區塊流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將區塊資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - type 應固定為 "wp_block"
  - status 未指定時應預設為 "draft"
  - author 應預設為當前用戶
  - 指定 content 時，區塊應儲存 block markup 內容
  - 未指定 content 時，content 應為空
  - 指定 password 時，區塊的 content.protected 應為 true
  - 指定 date 與 status=future 時，區塊應記錄排程日期
  - 指定 meta 時，區塊應設定對應的自訂中繼資料

---

#### GenerateUniqueSlug
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, title, slug（選填）
- **Description**:
  - What: 系統為區塊生成唯一的 slug。若未提供自訂 slug，則從 title 自動生成；若 slug 與現有區塊碰撞，自動加上 "-2" 後綴以確保唯一性。
  - Why: slug 作為區塊的 URL 友善名稱必須唯一，系統需自動處理碰撞以確保所有區塊都有可用的永久連結。
  - When: 系統需為區塊生成或確認唯一 slug。

##### Rules
- 前置（狀態）:
  - 區塊必須存在（blockId 對應的區塊記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未提供 slug 時，系統應從 title 自動生成 slug
  - 提供自訂 slug 時，區塊的 slug 應為指定值
  - 自動生成的 slug 與現有區塊碰撞時，應自動加上 "-2" 後綴
  - 自訂 slug 與現有區塊碰撞時，應自動加上 "-2" 後綴
  - 生成的 slug 不得為空

---

## Get Block 領域服務

> 描述父層 `GetBlock` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveBlockAccess
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統根據區塊狀態與請求者身份（角色與認證狀態），判定請求者是否有權存取該區塊。區塊操作一律需 Editor 以上角色，不論區塊狀態。
  - Why: 區塊為內部共用資源，所有狀態的區塊均需 Editor 以上才能存取，需在回傳資料前先確認存取權限。
  - When: 系統需判定某用戶是否有權存取指定區塊。

##### Rules
- 前置（狀態）:
  - 區塊必須存在，否則操作失敗（block not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未認證用戶無法存取任何狀態的區塊，操作失敗（authentication required）
  - Subscriber、Contributor、Author 無法存取區塊，操作失敗（permission denied）
  - Editor 以上可存取所有狀態的區塊（PUBLISH、DRAFT、PENDING、PRIVATE、TRASH、FUTURE）
  - 無權存取時操作失敗（permission denied）

---

#### ResolvePasswordProtection
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, providedPassword（nullable）, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統處理密碼保護區塊的存取：驗證請求中的密碼是否正確，或請求者是否有權繞過密碼限制。
  - Why: 密碼保護區塊需額外驗證密碼，但 Editor 以上可繞過此限制。
  - When: 系統需判定某用戶是否可讀取密碼保護區塊的內容。

##### Rules
- 前置（狀態）:
  - 區塊必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 區塊未設密碼時，直接允許存取
  - 提供正確密碼時，允許存取
  - Editor 以上無需密碼即可存取
  - 密碼保護區塊的 content.protected 應為 true

---

#### FilterResponseByContext
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockData, context, requesterId（nullable）, requesterRole（nullable）
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏原始內容，edit 提供完整編輯資料，embed 僅回傳嵌入所需的精簡欄位。
  - When: 系統需依照請求的 context 決定區塊回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - context 必須為 view、edit 或 embed 之一
- 後置（狀態）:
  - view context 回傳 rendered 欄位（title.rendered、content.rendered），不包含 raw 與 password 欄位
  - edit context 回傳所有欄位，包含 title.raw、content.raw、password
  - embed context 僅回傳精簡欄位：id、date、slug、type、link、title（rendered）
  - embed context 不包含 content 欄位

---

## List Blocks 領域服務

> 描述父層 `ListBlocks` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListVisibility
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: requesterId（nullable）, requesterRole（nullable）, requestedStatus（nullable）, context（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，驗證請求者是否有權列出區塊，並決定可查詢的區塊狀態範圍。
  - Why: 區塊列表僅限 Editor 以上角色存取，需在實際查詢前先確認存取權限。預設僅回傳 PUBLISH 狀態的區塊，但 Editor 以上可篩選其他狀態。
  - When: 系統需決定某用戶在列表查詢中可見的區塊狀態範圍及權限。

##### Rules
- 前置（狀態）:
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterRole` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 預設可見狀態為 PUBLISH
  - Editor 以上可篩選所有狀態（publish、draft、pending、private、trash）

---

#### ApplyQueryFilters
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: visibleStatuses, search, status
- **Description**:
  - What: 系統將各種查詢參數套用至區塊集合進行篩選，包含狀態篩選（status）與全文搜尋（search）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集，確保回傳的區塊符合所有指定條件。
  - When: 系統需對區塊集合套用查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 預設僅回傳 PUBLISH 狀態的區塊
  - 指定 status 時，結果僅包含該狀態的區塊
  - 指定 search 時，對區塊標題與內容進行全文搜尋
  - 搜尋無結果時回傳空陣列

---

#### BuildPaginatedResponse
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockIds, page, per_page, orderby, order, context
- **Description**:
  - What: 系統對區塊 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每個區塊的回應欄位進行過濾。
  - Why: 區塊列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。列表中每個區塊的欄位可見度依 context 決定，與 GetBlock 一致。
  - When: 系統需對區塊 ID 集合進行排序、分頁組裝，並依 context 過濾各區塊的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - per_page 不得超過 100，否則操作失敗（per_page must not exceed 100）
  - orderby 為 relevance 時，必須同時提供 search 參數
- 後置（狀態）:
  - per_page 預設為 10
  - page 預設為 1
  - orderby 預設為 date，order 預設為 desc
  - orderby 為 date 時，依發布日期排序
  - orderby 為 title 時，依標題排序
  - orderby 為 id 時，依區塊 ID 排序
  - orderby 為 slug 時，依 slug 排序
  - orderby 為 modified 時，依修改日期排序
  - orderby 為 author 時，依作者 ID 排序
  - orderby 為 relevance 時，依搜尋相關性排序
  - 回應應包含符合條件的區塊總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - view context（預設）：每個區塊回傳 rendered 欄位，不含 raw、password
  - edit context：每個區塊回傳所有欄位含 raw
  - embed context：每個區塊僅回傳精簡欄位（id、date、slug、type、link、title rendered）

---

## Update Block 領域服務

> 描述父層 `UpdateBlock` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, requesterId, requesterRole
- **Description**:
  - What: 系統驗證請求者（`requesterId` / `requesterRole`）是否具備更新指定區塊的權限。區塊更新僅限 Editor 以上角色。
  - Why: 更新區塊前必須確保請求者具備相應權限，避免未授權操作修改區塊狀態。
  - When: BlocksController 收到更新區塊的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterRole` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 區塊必須存在，否則操作失敗（block not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyPartialUpdate
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, title（nullable）, content（nullable）, slug（nullable）, status（nullable）, password（nullable）
- **Description**:
  - What: 系統對區塊執行部分更新（Partial Update），僅更新請求中提供的欄位，未提供的欄位保持不變。此操作會自動更新 modified 時間戳。slug 變更時同樣進行唯一性去重處理。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位，減少請求負擔，避免意外覆蓋未修改的欄位。
  - When: 系統需對區塊主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 區塊必須存在（blockId 對應的區塊記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - modified 時間戳自動更新為當前時間
  - 指定 title 時，區塊標題應更新為指定值
  - 指定 content 時，區塊內容應更新為指定值
  - 指定 slug 時，區塊的 slug 應更新為指定值（碰撞時自動加 "-2" 後綴）
  - 指定 status 時，區塊狀態應更新為指定值（支援 draft ↔ publish ↔ private 等狀態轉換）
  - 指定 password 時，區塊應設定密碼保護（content.protected 為 true）
  - 指定 password 為空字串時，應移除密碼保護（content.protected 為 false）

---

#### UpdateBlockMeta
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, meta（nullable）
- **Description**:
  - What: 系統更新區塊的自訂中繼資料。
  - Why: 中繼資料以區塊 ID 為鍵關聯，需在區塊記錄存在的前提下設定。
  - When: 系統需更新區塊的自訂中繼資料。

##### Rules
- 前置（狀態）:
  - 區塊必須存在（blockId 對應的區塊記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 meta 時，區塊的自訂中繼資料應更新為指定值

---

## Delete Block 領域服務

> 描述父層 `DeleteBlock` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service（TrashBlock、ForceDeleteBlock）。

### Commands

#### TrashBlock
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, requesterId, requesterRole
- **Description**:
  - What: 系統將區塊移至回收桶。區塊狀態變更為 TRASH，原始狀態被記錄以供日後還原使用。
  - Why: 提供「軟刪除」機制，讓區塊不會被立即永久移除，允許用戶在誤刪後還原。
  - When: 系統需將區塊移至回收桶（軟刪除）。

##### Rules
- 前置（狀態）:
  - 區塊必須存在，否則操作失敗（block not found）
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterRole` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 區塊狀態應變更為 TRASH
  - 原始狀態應被記錄以供日後還原
  - 從 PUBLISH 狀態移至回收桶後，區塊狀態為 TRASH
  - 從 DRAFT 狀態移至回收桶後，區塊狀態為 TRASH
  - 回收桶中的區塊仍可被 Editor 以上查詢

---

#### ForceDeleteBlock
- **Actor**: BlocksController
- **Aggregate**: Block
- **參數**: blockId, requesterId, requesterRole
- **Description**:
  - What: 系統永久刪除區塊。移除區塊本體及所有中繼資料（meta）。
  - Why: 提供永久移除區塊的能力，徹底清除區塊及其所有關聯資料，釋放系統資源。
  - When: 系統需永久刪除區塊及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 區塊必須存在，否則操作失敗（block not found）
  - `requesterId` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requesterRole` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 區塊應從資料庫中永久移除
  - 區塊的所有中繼資料（meta）應一併移除
  - 可永久刪除任何狀態的區塊（包含 TRASH、PUBLISH、DRAFT 等）
  - 刪除後以相同 ID 查詢，操作失敗（block not found）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | 父層 API Operation |
|----------------|--------------------------|-------------------|
| CheckCreatePermissions | `blocks-create-block.feature` | CreateBlock |
| ValidateCreateInput | `blocks-create-block.feature` | CreateBlock |
| InsertBlockRecord | `blocks-create-block.feature` | CreateBlock |
| GenerateUniqueSlug | `blocks-create-block.feature` | CreateBlock |
| ResolveBlockAccess | `blocks-get-block.feature` | GetBlock |
| ResolvePasswordProtection | `blocks-get-block.feature` | GetBlock |
| FilterResponseByContext | `blocks-get-block.feature` | GetBlock |
| ResolveListVisibility | `blocks-list-blocks.feature` | ListBlocks |
| ApplyQueryFilters | `blocks-list-blocks.feature` | ListBlocks |
| BuildPaginatedResponse | `blocks-list-blocks.feature` | ListBlocks |
| CheckUpdatePermissions | `blocks-update-block.feature` | UpdateBlock |
| ApplyPartialUpdate | `blocks-update-block.feature` | UpdateBlock |
| UpdateBlockMeta | `blocks-update-block.feature` | UpdateBlock |
| TrashBlock | `blocks-delete-block.feature` | TrashBlock |
| ForceDeleteBlock | `blocks-delete-block.feature` | DeleteBlock |
