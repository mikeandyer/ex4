# Event Storming: Font Faces Domain Services

> 本 ES 探索的是 Font Faces 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/font-faces/` 下各 `.feature` 檔案。

---

## Actors

- **FontFacesController** [系統]: Font Faces REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。字型面為字型家族的子資源，所有操作皆以父字型家族為作用域。

---

## Aggregates

### FontFace

> 字型面記錄，代表字型家族下的一個特定字型變體（由 fontStyle、fontWeight 等屬性組合定義）。字型面不支援更新操作，如需修改必須刪除後重新建立。

| 屬性 | 說明 |
|------|------|
| `id` | 字型面的唯一識別碼，由系統自動產生 |
| `parent` | 父字型家族的 ID，關聯至所屬的 FontFamily |
| `theme_json_version` | Theme JSON 版本號 |
| `font_face_settings` | 字型面設定物件，包含以下子屬性 |
| `font_face_settings.fontFamily` | CSS font-family 值（必填） |
| `font_face_settings.src` | 字型檔案來源 URL，可為單一字串或字串陣列（必填） |
| `font_face_settings.fontStyle` | 字型樣式，如 `normal`、`italic`、`oblique` |
| `font_face_settings.fontWeight` | 字型粗細，如 `400`、`700`、`100 900`（範圍） |
| `font_face_settings.fontDisplay` | 字型顯示策略，如 `auto`、`block`、`swap`、`fallback`、`optional` |
| `font_face_settings.fontStretch` | 字型伸縮，如 `normal`、`condensed`、`expanded` |
| `font_face_settings.unicodeRange` | Unicode 範圍，如 `U+0-FF` |
| `font_face_settings.preview` | 預覽圖片 URL |

---

## Create Font Face 領域服務

> 描述父層 `CreateFontFace` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `requester_id`, `requester_role`, `font_family_id`
- **Description**:
  - What: 系統驗證請求者是否具備建立字型面的權限。需為已認證用戶且角色為 Administrator。
  - Why: 字型面的建立與刪除屬於佈景主題管理操作，僅 Administrator 具備此權限，需在實際寫入前完成權限檢查。
  - When: FontFacesController 收到建立字型面的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `font_family_id`, `font_face_settings`
- **Description**:
  - What: 系統驗證建立字型面的輸入參數：父字型家族必須存在、`font_face_settings` 為必填 JSON 字串、其中 `fontFamily` 與 `src` 為必填欄位。同時透過 slug 進行重複偵測。
  - Why: 確保父資源存在性、必填欄位完整性、以及同一字型家族下不存在重複的字型面。
  - When: 系統需驗證建立字型面請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - `font_family_id` 對應的父字型家族必須存在，否則操作失敗（font family not found）
- 前置（參數）:
  - `font_face_settings` 為必填，未提供時操作失敗（font_face_settings is required）
  - `font_face_settings.fontFamily` 為必填，缺少時操作失敗（fontFamily is required）
  - `font_face_settings.src` 為必填，缺少時操作失敗（src is required）
  - `font_face_settings.fontStyle` 為選填
  - `font_face_settings.fontWeight` 為選填
  - `font_face_settings.fontDisplay` 為選填
  - `font_face_settings.fontStretch` 為選填
  - `font_face_settings.unicodeRange` 為選填
  - `font_face_settings.preview` 為選填
- 後置（狀態）:
  - 無

---

#### InsertFontFaceRecord
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `font_family_id`, `font_face_settings`
- **Description**:
  - What: 系統建立字型面記錄，將 `font_face_settings` 持久化。系統自動從 settings 中的 `fontFamily`、`fontStyle`、`fontWeight`、`unicodeRange` 等屬性組合生成標題與 slug。`parent` 設為父字型家族 ID。
  - Why: 這是建立字型面流程的核心寫入步驟，將字型面資料持久化至資料庫。
  - When: 系統需將字型面資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 父字型家族必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 FontFace 記錄建立並持久化
  - `id` 由系統自動產生
  - `parent` 設為父字型家族的 ID
  - `theme_json_version` 設為當前版本
  - `font_face_settings` 包含所有提供的設定值
  - 建立後可透過字型面列表查詢到新建的字型面

---

## Get Font Face 領域服務

> 描述父層 `GetFontFace` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckReadPermissions
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備讀取字型面的權限。需為已認證用戶且角色為 Contributor 以上。
  - Why: 字型面的讀取需要基礎的 read 能力，Subscriber 不具備此權限。
  - When: FontFacesController 收到查詢字型面的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveFontFaceAccess
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `font_family_id`, `font_face_id`
- **Description**:
  - What: 系統驗證父字型家族存在、字型面存在、且字型面確實屬於指定的父字型家族。若字型面存在但不屬於指定的父字型家族，視為資源不存在（避免洩露資源存在資訊）。
  - Why: 字型面為字型家族的子資源，需確保父子歸屬正確，防止跨家族存取。
  - When: 系統需驗證字型面的存在性與父子歸屬關係。

##### Rules
- 前置（狀態）:
  - `font_family_id` 對應的父字型家族必須存在，否則操作失敗（font family not found）
  - `font_face_id` 對應的字型面必須存在，否則操作失敗（font face not found）
  - 字型面的 `parent` 必須匹配 `font_family_id`，否則操作失敗（font face not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`id`、`parent`、`theme_json_version`、`font_face_settings`（含 fontFamily、src、fontStyle、fontWeight、fontDisplay、fontStretch、unicodeRange、preview）

---

## Delete Font Face 領域服務

> 描述父層 `DeleteFontFace` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `requester_id`, `requester_role`, `font_family_id`, `font_face_id`, `force`
- **Description**:
  - What: 系統驗證請求者是否具備刪除字型面的權限，並驗證父字型家族與字型面的存在性及歸屬關係。同時檢查 `force` 參數必須為 true（字型面不支援回收桶）。
  - Why: 字型面的刪除屬於佈景主題管理操作，僅 Administrator 具備此權限。字型面不支援軟刪除，必須使用永久刪除。
  - When: FontFacesController 收到刪除字型面的請求並完成認證後，呼叫本服務驗證權限與前置條件。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - `font_family_id` 對應的父字型家族必須存在，否則操作失敗（font family not found）
  - `font_face_id` 對應的字型面必須存在且屬於指定父字型家族，否則操作失敗（font face not found）
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（font faces do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteFontFace
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `font_family_id`, `font_face_id`
- **Description**:
  - What: 系統永久刪除指定的字型面記錄及其相關中繼資料（無回收桶）。刪除一個字型面不影響同字型家族下的其他字型面。
  - Why: 字型面不支援回收桶機制，所有刪除皆為永久刪除。需確保刪除操作的隔離性。
  - When: 系統需永久刪除字型面及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 字型面必須存在且屬於指定父字型家族
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 字型面記錄從資料庫中永久刪除，無法復原
  - 字型面的相關中繼資料一併移除
  - 刪除後以相同 ID 查詢，視為資源不存在
  - 同字型家族下的其他字型面不受影響（隔離性）

---

## List Font Faces 領域服務

> 描述父層 `ListFontFaces` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `requester_id`, `requester_role`, `font_family_id`
- **Description**:
  - What: 系統驗證請求者是否具備列出字型面的權限，並驗證父字型家族存在。需為已認證用戶且角色為 Contributor 以上。
  - Why: 字型面列表的讀取需要基礎的 read 能力，同時必須確保父字型家族存在。
  - When: FontFacesController 收到查詢字型面列表的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
  - `font_family_id` 對應的父字型家族必須存在，否則操作失敗（font family not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### BuildFontFaceListResponse
- **Actor**: FontFacesController
- **Aggregate**: FontFace
- **參數**: `font_family_id`, `page`, `per_page`, `include`, `exclude`, `orderby`, `order`
- **Description**:
  - What: 系統查詢指定父字型家族下的所有字型面，套用分頁與排序參數，組裝回應。僅回傳屬於指定父字型家族的字型面（範圍隔離），不同字型家族的字型面互不影響。
  - Why: 字型面列表需支援分頁與排序，並嚴格隔離不同字型家族的字型面。
  - When: 系統需查詢指定字型家族下的字型面列表並組裝分頁回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `orderby` 僅支援 `id` 或 `include`
  - `order` 限 `asc` / `desc`，預設為 `desc`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 僅回傳屬於指定父字型家族的字型面（範圍隔離）
  - 若無字型面，回傳空陣列
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 回應包含符合條件的字型面總筆數
  - 回應包含總頁數（= ceil(total / per_page)）
  - 每個字型面包含 `id`、`parent`、`theme_json_version`、`font_face_settings` 欄位

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreatePermissions, ValidateCreateInput, InsertFontFaceRecord | `font-faces-create-font-face.feature` | POST `/wp/v2/font-families/{font_family_id}/font-faces` |
| CheckReadPermissions, ResolveFontFaceAccess | `font-faces-get-font-face.feature` | GET `/wp/v2/font-families/{font_family_id}/font-faces/{id}` |
| CheckDeletePermissions, ForceDeleteFontFace | `font-faces-delete-font-face.feature` | DELETE `/wp/v2/font-families/{font_family_id}/font-faces/{id}` |
| CheckListPermissions, BuildFontFaceListResponse | `font-faces-list-font-faces.feature` | GET `/wp/v2/font-families/{font_family_id}/font-faces` |
