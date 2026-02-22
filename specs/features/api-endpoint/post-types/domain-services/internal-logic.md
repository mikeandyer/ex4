> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 文章類型 (Post Types) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-post-types-controller.php`

## 1. 權限模型

Post Types 端點為**唯讀**（READ-ONLY），僅提供 List 和 Get 操作，不支援建立、更新或刪除。

| 操作 | 所需能力 | 最低角色 |
|------|---------|---------|
| List（view/embed） | 無 | 任何人 |
| List（edit context） | `edit_posts`（任一 REST post type） | Contributor+ |
| Get（view/embed） | 無 | 任何人 |
| Get（edit context） | `edit_posts`（該特定 post type） | Contributor+（視 post type 而定） |

## 2. 各操作內部邏輯

### 2.1 List（文章類型列表）

#### 權限檢查
- `view` / `embed` context：公開，任何人可存取
- `edit` context：遍歷所有已註冊的 REST post type，檢查當前用戶是否對**任一** post type 具備 `edit_posts` 能力。若全部不具備，回傳 `403`

#### 輸入驗證
- `context`：`view`（預設）/ `edit` / `embed`

#### 商業邏輯
1. 呼叫 `get_post_types()`，取得所有已註冊的文章類型
2. 過濾條件：僅回傳 `show_in_rest = true` 的文章類型
3. **回傳格式為 JSON 物件**（以 slug 為 key），**不是陣列**：
   ```json
   {
     "post": { "name": "Posts", ... },
     "page": { "name": "Pages", ... },
     "attachment": { "name": "Media", ... }
   }
   ```
4. 內建且 `show_in_rest=true` 的文章類型：

   | slug | name | hierarchical | has_archive |
   |------|------|-------------|-------------|
   | post | Posts | false | false |
   | page | Pages | true | false |
   | attachment | Media | false | false |

5. 自訂文章類型（如 WooCommerce 的 `product`）若設定 `show_in_rest=true` 也會出現在列表中

#### 副作用
- 無

### 2.2 Get（取得單一文章類型）

#### 權限檢查
- `view` / `embed` context：公開，任何人可存取
- `edit` context：檢查當前用戶是否對**該特定 post type** 具備 `edit_posts` 能力

#### 輸入驗證
- post type slug：必須為已註冊且 `show_in_rest = true` 的文章類型。不存在或不可見回傳 `rest_type_invalid`（404）

#### 商業邏輯
1. 透過 `get_post_type_object()` 取得文章類型物件
2. 檢查 `show_in_rest` 是否為 `true`
3. 依據 `context` 參數過濾回傳欄位
4. `taxonomies` 欄位：僅回傳 `show_in_rest=true` 的關聯 taxonomy slug 陣列。若某 taxonomy 已註冊但 `show_in_rest=false`，不會出現在此陣列中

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
| has_archive | v | v | |
| taxonomies | v | v | |
| rest_base | v | v | v |
| rest_namespace | v | v | v |
| icon | v | v | v |
| template | v | v | v |
| template_lock | v | v | v |
| viewable | | v | |
| capabilities | | v | |
| supports | | v | |
| labels | | v | |
| visibility | | v | |

### List 回應格式

回傳為 **JSON 物件**（以 slug 為 key），非陣列：

```json
{
  "post": {
    "name": "Posts",
    "slug": "post",
    "description": "",
    "hierarchical": false,
    "has_archive": false,
    "taxonomies": ["category", "post_tag"],
    "rest_base": "posts",
    "rest_namespace": "wp/v2",
    "icon": "dashicons-admin-post",
    "template": [],
    "template_lock": false
  },
  "page": {
    "name": "Pages",
    "slug": "page",
    "description": "",
    "hierarchical": true,
    "has_archive": false,
    "taxonomies": [],
    "rest_base": "pages",
    "rest_namespace": "wp/v2",
    "icon": "dashicons-admin-page",
    "template": [],
    "template_lock": false
  },
  "attachment": {
    "name": "Media",
    "slug": "attachment",
    "description": "",
    "hierarchical": false,
    "has_archive": false,
    "taxonomies": [],
    "rest_base": "media",
    "rest_namespace": "wp/v2",
    "icon": "dashicons-admin-media",
    "template": [],
    "template_lock": false
  }
}
```

### 內建文章類型的分類法關聯

| 文章類型 | 關聯 taxonomy |
|---------|--------------|
| post | `category`, `post_tag` |
| page | （無） |
| attachment | （無） |

## 4. 與 Feature 規格的差異

### 4.1 Feature 未涵蓋的內部邏輯

| 項目 | WordPress 內部行為 | Feature 現況 |
|------|-------------------|-------------|
| `show_in_rest` 過濾 | 僅 `show_in_rest=true` 的文章類型可見。`revision`、`nav_menu_item` 等內建但 `show_in_rest=false` 的類型不會出現 | 未明確測試不可見類型被排除的行為 |
| `taxonomies` 過濾 | `taxonomies` 陣列僅包含 `show_in_rest=true` 的 taxonomy | 未測試不可見 taxonomy 被排除的行為 |
| `template` 和 `template_lock` | view/embed context 均包含這兩個欄位 | es.md 中 embed context 未列出 `template` 和 `template_lock`，Feature 中未測試 |
| `edit_posts` 能力範圍 | Contributor 具備 `edit_posts`（自己的草稿），理論上可使用 edit context | Feature 僅測試 Editor 和 Administrator 的 edit context |
| Subscriber edit context | Subscriber 不具備 `edit_posts`，無法使用 edit context | 未測試 Subscriber 被拒絕的場景 |
| `has_archive` 型別 | 可為 `boolean` 或 `string`（自訂彙整路由） | Feature 僅測試 boolean 值 |
| `viewable` 欄位 | edit context 包含 `viewable` 布林值，表示該類型是否可在前台檢視 | 未測試 `viewable` 的具體值 |
| `supports` 欄位 | edit context 包含 `supports` 物件，描述支援的功能（title, editor, thumbnail 等） | 未驗證 `supports` 的具體內容 |

### 4.2 Feature 已涵蓋且與內部邏輯一致

- 未認證用戶可查詢公開文章類型列表（view context）
- 回傳格式為以 slug 為 key 的物件（非陣列）
- 內建文章類型（post, page, attachment）正確列出
- edit context 需認證
- Editor 和 Administrator 可使用 edit context
- edit context 回傳額外欄位（viewable, capabilities, supports, labels, visibility）
- view context 不含 edit 限定欄位
- embed context 僅含精簡欄位（name, slug, icon）
- 文章類型的 hierarchical 屬性正確反映（page=true, post/attachment=false）
- 文章類型的 taxonomies 關聯正確（post 關聯 category 和 post_tag）
- 自訂文章類型可出現在列表中
- Subscriber 和 Contributor 可查詢 view context 列表
