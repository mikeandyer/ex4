# Event Storming: Navigations Domain Services

> 本 ES 探索的是 Navigations 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/navigations/` 下各 `.feature` 檔案。

---

## Actors

- **NavigationsController** [系統]: Navigations REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Navigation
> 導航選單記錄，用於定義網站的導航結構。導航為 `wp_navigation` post type，使用區塊標記語言（block markup）定義導航連結結構。導航為佈景主題層級資源，建立、更新、刪除需 Editor 以上角色，但已發布的導航可被任何人讀取。

| 屬性 | 說明 |
|------|------|
| `id` | 導航唯一識別碼，由系統自動產生 |
| `title` | 導航標題（物件格式，含 rendered / raw） |
| `content` | 區塊標記語言內容，定義導航連結結構（物件格式，含 rendered / raw） |
| `status` | 導航狀態：draft / publish / private / trash |
| `slug` | URL 友善名稱，由標題自動生成或自訂 |
| `type` | 固定為 `wp_navigation` |
| `date` | 建立時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 建立時間（GMT，ISO 8601 格式） |
| `modified` | 最後修改時間（本地時間，ISO 8601 格式） |
| `modified_gmt` | 最後修改時間（GMT，ISO 8601 格式） |
| `guid` | 全域唯一識別碼 |

---

## Create Navigation 領域服務

> 描述父層 `CreateNavigation` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立導航的權限。需已認證且角色為 Editor 以上。
  - Why: 導航為佈景主題層級資源，僅 Editor 以上角色可建立導航，避免未授權的佈景主題變更。
  - When: NavigationsController 收到建立導航的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `title`, `content`（可選）, `status`（可選）, `slug`（可選）
- **Description**:
  - What: 系統驗證建立導航的輸入參數，包含標題必填檢查。
  - Why: 在實際寫入前確保輸入參數合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立導航請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `title` 為必填，未提供時操作失敗（title is required）
- 後置（狀態）:
  - 無

---

#### InsertNavigationRecord
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `title`, `content`（可選）, `status`（可選）, `slug`（可選）
- **Description**:
  - What: 系統建立導航記錄，設定 type 為 `wp_navigation`，套用預設值（status 預設為 draft），並自動生成唯一 slug。
  - Why: 這是建立導航流程的核心寫入步驟，將導航資料持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將導航資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `type` 應固定為 `wp_navigation`
  - `status` 未指定時應預設為 `draft`
  - 指定 `status` 為 publish 時，導航狀態應為 publish
  - 指定 `status` 為 private 時，導航狀態應為 private
  - 未提供 `slug` 時，系統應從 `title` 自動生成 slug
  - 提供自訂 `slug` 時，導航的 slug 應為指定值
  - 自動生成的 slug 與現有導航碰撞時，應自動加上 "-2" 後綴以確保唯一性
  - `date` 由系統自動設定為建立當下時間
  - `content` 若提供，應儲存區塊標記語言內容

---

## Get Navigation 領域服務

> 描述父層 `GetNavigation` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveNavigationAccess
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_id`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據導航狀態與請求者的認證狀態及角色，判定請求者是否有權存取該導航。
  - Why: 已發布導航可被任何人存取，但 draft / private / trash 狀態的導航僅 Editor 以上可存取，需在回傳資料前確認存取權限。
  - When: 系統需判定某用戶是否有權存取指定導航。

##### Rules
- 前置（狀態）:
  - 導航必須存在，否則操作失敗（navigation not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - status 為 publish 時，任何人（含未認證）皆可存取
  - status 為 draft 時，僅 Editor 以上可存取
  - status 為 private 時，僅 Editor 以上可存取
  - status 為 trash 時，僅 Editor 以上可存取
  - 未認證用戶僅可存取 publish 狀態的導航
  - 無權存取時操作失敗（authentication required 或 permission denied）

---

#### FilterNavigationResponseByContext
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigationData`, `context`, `requester_id`（nullable）, `requester_role`（nullable）
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾導航的回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 隱藏原始內容，edit 提供完整編輯資料含 raw 欄位，embed 僅回傳精簡欄位。
  - When: 系統需依照請求的 context 決定導航回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
  - edit context 需要 `requester_role` 為 Editor 以上，否則操作失敗（authentication required 或 permission denied）
- 後置（狀態）:
  - view context（預設）：回傳 id、date、date_gmt、modified、modified_gmt、slug、status、type、guid、title（rendered）、content（rendered）
  - edit context：回傳所有 view 欄位，title 與 content 額外含 raw 欄位
  - embed context：僅回傳精簡欄位 — id、title（rendered）、slug、date、type
  - embed context 不包含：date_gmt、modified、modified_gmt、status、content、guid

---

## Update Navigation 領域服務

> 描述父層 `UpdateNavigation` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `requester_id`, `requester_role`, `navigation_id`
- **Description**:
  - What: 系統驗證請求者是否具備更新指定導航的權限。需已認證且角色為 Editor 以上。
  - Why: 導航為佈景主題層級資源，僅 Editor 以上角色可修改導航內容。
  - When: NavigationsController 收到更新導航的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 導航（`navigation_id`）必須存在，否則操作失敗（navigation not found）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `navigation_id` 為必填
- 後置（狀態）:
  - 無

---

#### ApplyNavigationPartialUpdate
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_id`, `title`（nullable）, `content`（nullable）, `status`（nullable）, `slug`（nullable）
- **Description**:
  - What: 系統對導航執行部分更新（Partial Update），僅更新請求中提供的欄位，未提供的欄位保持不變。此操作會自動建立修訂版（revision），並更新 modified 時間戳。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位，減少請求負擔，避免意外覆蓋未修改的欄位。
  - When: 系統需對導航主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 導航必須存在（`navigation_id` 對應的導航記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 若提供 `title`，導航標題應更新為指定值
  - 若提供 `content`，導航內容應更新為指定的區塊標記語言
  - 若提供 `status`，導航狀態應變更為指定值（支援 draft -> publish、publish -> private 等轉換）
  - 若提供 `slug`，導航 slug 應更新為指定值
  - `modified` 時間戳自動更新為當前時間
  - 系統自動建立一筆修訂版（revision）

---

## Delete Navigation 領域服務

> 描述父層 `DeleteNavigation` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashNavigation、ForceDeleteNavigation、RestoreNavigation）。

### Commands

#### TrashNavigation
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將導航移至回收桶。導航狀態變更為 trash，原始狀態被記錄以供日後還原使用。
  - Why: 提供「軟刪除」機制，讓導航不會被立即永久移除，允許用戶在誤刪後還原。
  - When: 系統需將導航移至回收桶（預設刪除行為）。

##### Rules
- 前置（狀態）:
  - 導航必須存在，否則操作失敗（navigation not found）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 導航狀態應變更為 trash
  - 回傳導航物件，status 為 trash

---

#### ForceDeleteNavigation
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統永久刪除導航。移除導航本體及所有關聯資料。
  - Why: 提供永久移除導航的能力，徹底清除不需要的導航結構。
  - When: 系統需永久刪除導航（force=true 時觸發）。

##### Rules
- 前置（狀態）:
  - 導航必須存在，否則操作失敗（navigation not found）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 導航應從資料庫中永久移除
  - 刪除後以相同 `navigation_id` 查詢，視為資源不存在

---

#### RestoreNavigation
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將回收桶中的導航還原。導航狀態從 trash 恢復為 draft。
  - Why: 允許用戶從回收桶中救回誤刪的導航，恢復至可編輯狀態。
  - When: 系統需將回收桶中的導航還原為可編輯狀態。

##### Rules
- 前置（狀態）:
  - 導航必須存在，否則操作失敗（navigation not found）
  - 導航狀態必須為 trash，否則操作失敗（navigation is not in trash）
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 導航狀態應恢復為 draft

---

## List Navigations 領域服務

> 描述父層 `ListNavigations` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListVisibility
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `requested_status`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，決定該請求者可查詢哪些導航狀態，並驗證 context 參數的使用權限。
  - Why: 不同角色對導航列表有不同的可見範圍，需在實際查詢前先確定允許的狀態集合，避免洩漏未授權的導航資料。
  - When: 系統需決定某用戶在列表查詢中可見的導航狀態範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 edit，用戶必須已認證，否則操作失敗（authentication required）
  - 若 `requested_status` 為非 publish 狀態，用戶必須已認證且為 Editor 以上，否則操作失敗（authentication required）
- 後置（狀態）:
  - 未認證用戶的可見狀態僅包含 publish
  - Editor 以上可篩選 draft、private、trash 等狀態

---

#### ApplyNavigationQueryFilters
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `visible_statuses`, `search`, `slug`, `orderby`, `order`
- **Description**:
  - What: 系統將各種查詢參數套用至導航集合進行篩選，包含搜尋（search）、slug 篩選、排序（orderby / order）。
  - Why: 列表查詢支援多種篩選與排序維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對導航集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 預設依日期降序排列
  - 指定 `search` 時，對標題與內容進行搜尋
  - 搜尋無結果時回傳空陣列
  - 指定 `orderby` 為 title 時，依標題排序
  - 指定 `orderby` 為 id 時，依導航 ID 排序
  - 指定 `orderby` 為 slug 時，依 slug 排序
  - 指定 `orderby` 為 date 時，依發布日期排序
  - 指定 `orderby` 為 modified 時，依修改日期排序
  - 指定 `order` 為 asc 時，升序排列；desc 時，降序排列

---

#### BuildPaginatedNavigationResponse
- **Actor**: NavigationsController
- **Aggregate**: Navigation
- **參數**: `navigation_ids`, `page`, `per_page`, `offset`, `context`
- **Description**:
  - What: 系統對導航集合執行分頁，並依 context（view / edit / embed）對每個導航的回應欄位進行過濾。
  - Why: 導航列表需支援分頁機制，並提供總筆數與總頁數資訊。列表中每個導航的欄位可見度依 context 決定。
  - When: 系統需對導航集合進行分頁組裝，並依 context 過濾回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - 回應應包含符合條件的導航總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - view context（預設）：每個導航回傳 rendered 欄位，不含 raw
  - edit context：每個導航回傳所有欄位含 raw
  - embed context：每個導航僅回傳精簡欄位（id、title rendered、slug、date、type）
  - 導航的 type 應固定為 `wp_navigation`
