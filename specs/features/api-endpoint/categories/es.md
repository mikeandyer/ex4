# 分類管理 (Categories) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/categories/

## Actor（角色）

| 角色 | 說明 | 分類相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有分類操作 |
| Editor | 編輯 | 管理所有分類（建立、更新、刪除） |
| Author | 作者 | 僅能閱讀分類 |
| Contributor | 投稿者 | 僅能閱讀分類 |
| Subscriber | 訂閱者 | 僅能閱讀分類 |

## Aggregate: Category（分類聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | integer | Y | 主鍵（唯讀） | view, edit, embed |
| count | integer | Y | 該分類下的文章數（唯讀） | view, edit |
| description | string | N | 分類描述 | view, edit |
| link | URI | Y | 分類前台 URL（唯讀） | view, edit |
| name | string | Y | 分類名稱（建立時必填） | view, edit, embed |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| taxonomy | string | Y | 分類法類型（唯讀，固定為 "category"） | view, edit, embed |
| parent | integer | N | 父分類 ID（支援階層，預設 0） | view, edit |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | id, count, description, link, name, slug, taxonomy, parent, meta |
| edit | 編輯模式（需認證） | 所有欄位，含可編輯原始值 |
| embed | 嵌入模式（精簡） | id, name, slug, taxonomy, link |

## Commands（命令）

### CreateCategory 建立分類

- **端點**: `POST /wp/v2/categories`
- **認證**: 必須
- **參數**:
  - name (必填)
  - description, slug, parent, meta
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 manage_categories 能力）
  - name 不得為空
  - parent 若有指定，必須為已存在的分類 ID
- **後置條件**:
  - 分類已建立
  - slug 自動生成且唯一
  - taxonomy 固定為 "category"
  - count 初始為 0

### UpdateCategory 更新分類

- **端點**: `POST /wp/v2/categories/{id}` 或 `PUT /wp/v2/categories/{id}`
- **認證**: 必須
- **參數**: name, description, slug, parent, meta（皆為可選）
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 manage_categories 能力）
  - 分類存在
  - parent 若有指定，必須為已存在的分類 ID
  - parent 不得為自身（不可循環參照）
- **後置條件**:
  - 分類已更新

### DeleteCategory 刪除分類

- **端點**: `DELETE /wp/v2/categories/{id}?force=true`
- **認證**: 必須
- **參數**: force (必須為 true，分類不支援回收桶)
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 delete_categories 能力）
  - 分類存在
  - force=true（必須）
- **後置條件**:
  - 分類從資料庫中永久移除
  - 相關 term_relationships 一併刪除
  - 相關 term_meta 一併刪除

## Queries（查詢）

### GetCategory 取得單一分類

- **端點**: `GET /wp/v2/categories/{id}`
- **認證**: 可選
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 分類存在
  - context=edit: 需認證且有 manage_categories 能力

### ListCategories 分類列表

- **端點**: `GET /wp/v2/categories`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page
  - Context: context (view/edit/embed)
  - 篩選: exclude, include, parent, post, slug, hide_empty
  - 搜尋: search
  - 排序: orderby (id/include/name/slug/include_slugs/term_group/description/count), order (asc/desc)

## 業務規則

### R1: Slug 自動生成
- 從 name 自動產生 slug（英文轉 kebab-case）
- slug 重複時自動加數字後綴（my-category -> my-category-2）
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列表查詢 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 取得單一 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 建立分類 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 更新分類 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除分類 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R3: 階層結構 (Hierarchy)
- 分類支援父子階層（透過 parent 欄位）
- parent=0 表示頂層分類（預設）
- 可多層巢狀
- 不可循環參照（parent 不可為自身或其子分類）

### R4: hide_empty 篩選
- hide_empty=true: 僅返回 count > 0 的分類
- 預設 hide_empty=false: 返回所有分類

### R5: force=true 刪除
- 分類不支援回收桶機制
- 刪除時必須帶 force=true 參數
- 未帶 force=true 時回傳錯誤

### R6: Context 回應控制
- view（預設）: 回傳標準欄位
- edit: 回傳所有欄位，需認證且有 manage_categories 能力
- embed: 精簡回應，僅含 id, name, slug, taxonomy, link
