> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 標籤 (Tags) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-terms-controller.php`

## 1. 權限模型

Tags 與 Categories 共用 `WP_REST_Terms_Controller`。Tags 為非階層式（non-hierarchical）taxonomy，無 `parent` 欄位。

| 操作 | 所需能力 | 對應能力 | 最低角色 |
|------|---------|---------|---------|
| List（view/embed） | 無 | 公開 | 任何人 |
| List（edit context） | `edit_terms` | `manage_categories` | Editor |
| Get（view/embed） | 無 | 公開 | 任何人 |
| Get（edit context） | `edit_term` | `manage_categories` | Editor |
| Create | `edit_terms` | `manage_categories` | Editor |
| Update | `edit_term` | `manage_categories` | Editor |
| Delete | `delete_term` | `delete_categories` | Editor |

> 注意：Tags 的權限能力名稱仍為 `manage_categories` / `delete_categories`，這是 WordPress 的歷史設計，並非筆誤。

## 2. 各操作內部邏輯

### 2.1 Create（建立標籤）

#### 權限檢查
- 呼叫 `check_permissions('create')`
- 檢查當前用戶是否具備 `edit_terms` 能力（對應 `manage_categories`）
- 未認證或權限不足回傳 `403`

#### 輸入驗證
- `name`：必填，不得為空字串。空值回傳 `rest_invalid_param`（400）
- `slug`：選填，若未提供則由 `name` 自動生成
- `description`：選填，預設為空字串 `""`
- `meta`：選填，物件格式
- **無 `parent` 欄位**：Tags 為非階層式，不支援父子關係

#### 商業邏輯
1. 透過 `wp_slash()` 處理輸入的 `name` 和 `description`
2. 呼叫 `wp_insert_term($name, 'post_tag', $args)` 寫入資料庫
3. Slug 生成邏輯：
   - 若未指定 slug，從 `name` 自動產生（`sanitize_title()` 轉換）
   - 若 slug 已存在，自動附加數字後綴（例：`nextjs` -> `nextjs-2`）
4. 若同 taxonomy 中已存在相同 `name` 的 term，回傳 `term_exists`（400）
5. `taxonomy` 欄位固定為 `"post_tag"`，不可由使用者指定
6. `count` 初始為 `0`

#### 副作用
1. 觸發 `rest_insert_post_tag` action（`$term`, `$request`, `creating=true`）
2. 若有 `meta` 欄位，呼叫 `$this->meta->update_value()` 更新 term_meta
3. 觸發 `rest_after_insert_post_tag` action
4. 回傳 HTTP `201 Created`，Location header 指向新建標籤 URL

### 2.2 Get（取得單一標籤）

#### 權限檢查
- `view` / `embed` context：公開，任何人可存取
- `edit` context：呼叫 `check_permissions('edit')`，需具備 `edit_term`（`manage_categories`）能力

#### 輸入驗證
- `id`：必須為已存在的 term ID，且 taxonomy 為 `post_tag`。不存在回傳 `rest_term_invalid`（404）

#### 商業邏輯
- 透過 `get_term()` 取得 term 物件
- 依據 `context` 參數過濾回傳欄位

#### 副作用
- 無

### 2.3 List（標籤列表）

#### 權限檢查
- `view` / `embed` context：公開
- `edit` context：需具備 `edit_terms`（`manage_categories`）能力
- `post` 參數：若指定的文章非公開，需具備 `read_post` 能力

#### 輸入驗證
- `page`：正整數，預設 `1`
- `per_page`：正整數，預設 `10`，最大 `100`。超過 100 回傳錯誤
- `search`：字串，選填
- `exclude`：ID 陣列，選填
- `include`：ID 陣列，選填
- `order`：`asc`（預設） 或 `desc`
- `orderby`：`id` / `include` / `name`（預設） / `slug` / `include_slugs` / `term_group` / `description` / `count`
- `hide_empty`：布林值，預設 `false`
- `post`：文章 ID，僅回傳該文章關聯的標籤
- `slug`：slug 陣列，選填
- `offset`：整數，選填（**Tags 專屬，Categories 不支援**）

#### 商業邏輯
1. 使用 `get_terms()` 查詢，傳入所有篩選條件
2. `hide_empty=true` 時僅回傳 `count > 0` 的標籤
3. `orderby=include` 時按照 `include` 陣列的順序排列結果
4. Tags 支援 `offset` 參數（跳過前 N 筆），Categories 不支援
5. Tags 不支援 `parent` 篩選（非階層式）

#### 副作用
- 設定回應 header：`X-WP-Total`（總筆數）、`X-WP-TotalPages`（總頁數）

### 2.4 Update（更新標籤）

#### 權限檢查
- 呼叫 `check_permissions('edit')`
- 需具備 `edit_term`（`manage_categories`）能力

#### 輸入驗證
- `id`：必須為已存在的 term，不存在回傳 404
- `name`：選填，若提供不得為空
- `slug`：選填
- `description`：選填
- `meta`：選填
- **無 `parent` 欄位**

#### 商業邏輯
1. 透過 `wp_slash()` 處理輸入
2. 呼叫 `wp_update_term($term_id, 'post_tag', $args)` 更新

#### 副作用
1. 觸發 `rest_insert_post_tag` action（`$term`, `$request`, `creating=false`）
2. 若有 `meta` 欄位，更新 term_meta
3. 觸發 `rest_after_insert_post_tag` action
4. 回傳 HTTP `200 OK`

### 2.5 Delete（刪除標籤）

#### 權限檢查
- 呼叫 `check_permissions('delete')`
- 需具備 `delete_term`（`delete_categories`）能力

#### 輸入驗證
- `id`：必須為已存在的 term，不存在回傳 404
- `force`：**必須為 `true`**。Tags 不支援回收桶（trash），未帶 `force=true` 回傳 `501 Not Implemented`（`rest_trash_not_supported`）

#### 商業邏輯
1. 先取得 term 的完整資料作為 `previous` 快照
2. 呼叫 `wp_delete_term($term_id, 'post_tag')` 永久刪除
3. 文章與該標籤的關聯（`term_relationships`）自動移除
4. 該標籤的所有 `term_meta` 自動移除
5. 因為非階層式，**不存在子標籤 parent 歸零的問題**

#### 副作用
1. 觸發 `rest_delete_post_tag` action
2. 回傳 `200 OK`，body 為 `{ "deleted": true, "previous": { ... } }`

## 3. 回應格式

### Context 欄位對照

| 欄位 | view | edit | embed |
|------|------|------|-------|
| id | v | v | v |
| count | v | v | |
| description | v | v | |
| link | v | v | v |
| name | v | v | v |
| slug | v | v | v |
| taxonomy | v | v | v |
| meta | v | v | |

> 注意：Tags 無 `parent` 欄位，這是與 Categories 最大的結構差異。

### Delete 回應格式

```json
{
  "deleted": true,
  "previous": {
    "id": 12,
    "count": 0,
    "description": "React 全端框架",
    "link": "https://example.com/tag/nextjs/",
    "name": "NextJS",
    "slug": "nextjs",
    "taxonomy": "post_tag",
    "meta": []
  }
}
```

### List 回應 Header

| Header | 說明 |
|--------|------|
| X-WP-Total | 符合條件的總筆數 |
| X-WP-TotalPages | 總頁數 |

### 與 Categories 的差異摘要

| 特性 | Categories | Tags |
|------|-----------|------|
| taxonomy 值 | `category` | `post_tag` |
| 階層結構 | 支援（有 `parent` 欄位） | 不支援（無 `parent` 欄位） |
| `parent` 篩選（List） | 支援 | 不支援 |
| `offset` 參數（List） | 不支援 | 支援 |
| 刪除時子項 parent 歸零 | 有此行為 | 不適用 |
| Action hook 名稱 | `rest_insert_category` | `rest_insert_post_tag` |
| 預設項目 | 有預設「未分類」 | 無預設標籤 |

## 4. 與 Feature 規格的差異

### 4.1 Feature 未涵蓋的內部邏輯

| 項目 | WordPress 內部行為 | Feature 現況 |
|------|-------------------|-------------|
| `wp_slash()` 處理 | 所有文字輸入經 `wp_slash()` 處理以保留反斜線 | 未測試 |
| `term_exists` 錯誤 | 同 taxonomy 內 name 重複時回傳 400（`term_exists`） | 未測試重複 name 場景 |
| `rest_insert_post_tag` action | 建立/更新時觸發，參數含 `creating` 布林值 | 未驗證事件觸發 |
| `rest_after_insert_post_tag` action | 建立/更新後觸發（meta 更新完畢後） | 未驗證事件觸發 |
| `rest_delete_post_tag` action | 刪除時觸發 | 未驗證事件觸發 |
| Location header | 建立成功回傳 201 + Location header | 未驗證 HTTP 狀態碼及 header |
| `offset` 參數 | Tags 支援 offset 跳過前 N 筆 | 未測試 offset 功能 |
| include_slugs orderby | 支援依 slug 陣列順序排列 | 未測試 |
| term_group orderby | 支援依 term_group 排列 | 未測試 |
| post 篩選需 read_post | 若文章非公開，需有 read_post 能力 | 未測試非公開文章場景 |

### 4.2 Feature 已涵蓋且與內部邏輯一致

- 角色權限矩陣（Editor+ 可建立/更新/刪除，公開可讀取）
- Slug 自動生成與碰撞處理（`-2` 後綴）
- force=true 必要性與 501 回傳
- 刪除時移除文章關聯與 term_meta
- Context 欄位過濾（view/edit/embed）
- 分頁查詢與 per_page 上限 100
- 多種排序方式（name/id/slug/count/description/include）
- hide_empty 篩選
- 無 parent 欄位（非階層式結構已正確反映）
