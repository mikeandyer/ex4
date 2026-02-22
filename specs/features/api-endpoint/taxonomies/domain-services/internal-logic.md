> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 分類法 (Taxonomies) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-taxonomies-controller.php`

## 1. 權限模型

Taxonomies 端點為**唯讀**（READ-ONLY），僅提供 List 和 Get 操作，不支援建立、更新或刪除。

| 操作 | 所需能力 | 最低角色 |
|------|---------|---------|
| List（view/embed） | 無 | 任何人 |
| List（edit context） | `assign_terms`（任一 taxonomy） | Editor（視 taxonomy 而定） |
| Get（view/embed） | 無 | 任何人 |
| Get（edit context） | `assign_terms`（該 taxonomy） | Editor（視 taxonomy 而定） |

> 注意：edit context 的權限檢查是 `assign_terms`，而非 `edit_terms` 或 `manage_terms`。只要對任何一個 REST taxonomy 具備 `assign_terms` 能力即可查看 edit context 的列表。

## 2. 各操作內部邏輯

### 2.1 List（分類法列表）

#### 權限檢查
- `view` / `embed` context：公開，任何人可存取
- `edit` context：遍歷所有已註冊的 taxonomy，檢查當前用戶是否對**任一** taxonomy 具備 `assign_terms` 能力。若全部不具備，回傳 `403`

#### 輸入驗證
- `context`：`view`（預設）/ `edit` / `embed`
- `type`：文章類型 slug，選填。用於篩選僅與指定文章類型關聯的 taxonomy

#### 商業邏輯
1. 呼叫 `get_taxonomies()`，取得所有已註冊的 taxonomy
2. 過濾條件：僅回傳 `show_in_rest = true` 的 taxonomy
3. 若指定 `type` 參數：進一步過濾，僅回傳 `object_type` 包含該文章類型的 taxonomy
4. **回傳格式為 JSON 物件**（以 slug 為 key），**不是陣列**。例：
   ```json
   {
     "category": { "name": "Categories", ... },
     "post_tag": { "name": "Tags", ... }
   }
   ```
5. 內建公開 taxonomy：`category`（階層式）和 `post_tag`（非階層式）

#### 副作用
- 無

### 2.2 Get（取得單一分類法）

#### 權限檢查
- `view` / `embed` context：公開，任何人可存取
- `edit` context：檢查當前用戶是否對**該特定 taxonomy** 具備 `assign_terms` 能力

#### 輸入驗證
- taxonomy slug：必須為已註冊且 `show_in_rest = true` 的 taxonomy。不存在或不可見回傳 `rest_taxonomy_invalid`（404）

#### 商業邏輯
1. 透過 `get_taxonomy()` 取得 taxonomy 物件
2. 檢查 `show_in_rest` 是否為 `true`
3. 依據 `context` 參數過濾回傳欄位

#### 副作用
- 無

## 3. 回應格式

### Context 欄位對照

| 欄位 | view | edit | embed |
|------|------|------|-------|
| name | v | v | v |
| slug | v | v | v |
| description | v | v | |
| hierarchical | v | v | |
| types | v | v | |
| rest_base | v | v | v |
| rest_namespace | v | v | v |
| capabilities | | v | |
| labels | | v | |
| show_cloud | | v | |
| visibility | | v | |

### List 回應格式

回傳為 **JSON 物件**（以 slug 為 key），非陣列：

```json
{
  "category": {
    "name": "Categories",
    "slug": "category",
    "description": "",
    "hierarchical": true,
    "types": ["post"],
    "rest_base": "categories",
    "rest_namespace": "wp/v2"
  },
  "post_tag": {
    "name": "Tags",
    "slug": "post_tag",
    "description": "",
    "hierarchical": false,
    "types": ["post"],
    "rest_base": "tags",
    "rest_namespace": "wp/v2"
  }
}
```

### 內建 Taxonomy 參考

| slug | name | hierarchical | types | rest_base |
|------|------|-------------|-------|-----------|
| category | Categories | true | `["post"]` | categories |
| post_tag | Tags | false | `["post"]` | tags |

## 4. 與 Feature 規格的差異

### 4.1 Feature 未涵蓋的內部邏輯

| 項目 | WordPress 內部行為 | Feature 現況 |
|------|-------------------|-------------|
| `show_in_rest` 過濾 | 僅 `show_in_rest=true` 的 taxonomy 可見。`nav_menu` 等內建但 `show_in_rest=false` 的 taxonomy 不會出現 | Feature 中 `nav_menu` 範例假設其可見，但實際上預設 `show_in_rest=false` |
| `assign_terms` 權限 | edit context 檢查的是 `assign_terms`，不是 `edit_terms` 或 `manage_terms` | Feature 僅測試 Editor/Administrator，未精確驗證具體能力名稱 |
| embed context 欄位 | embed 包含 `rest_base` 和 `rest_namespace`（不僅是 name 和 slug） | es.md 中記載 embed 僅含 name 和 slug，與實際不符 |
| Subscriber edit context | Subscriber 不具備任何 taxonomy 的 `assign_terms`，無法使用 edit context | 未測試 Subscriber 被拒絕的場景 |
| 非公開 taxonomy | `show_in_rest=false` 的 taxonomy 完全不會出現在 API 回應中 | 未明確測試此過濾行為 |

### 4.2 Feature 已涵蓋且與內部邏輯一致

- 未認證用戶可查詢公開 taxonomy 列表（view context）
- 依文章類型（type）篩選 taxonomy
- 回傳格式為以 slug 為 key 的物件（非陣列）
- edit context 需認證
- Editor 和 Administrator 可使用 edit context
- edit context 回傳額外欄位（capabilities、labels、show_cloud、visibility）
- view context 不含 edit 限定欄位
- 內建 taxonomy 的 hierarchical 屬性正確反映
