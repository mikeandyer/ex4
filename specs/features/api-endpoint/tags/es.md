# 標籤管理 (Tags) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/tags/

## Actor（角色）

| 角色 | 說明 | 標籤相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有標籤操作 |
| Editor | 編輯 | 管理所有標籤（建立、更新、刪除） |
| Author | 作者 | 僅能閱讀標籤 |
| Contributor | 投稿者 | 僅能閱讀標籤 |
| Subscriber | 訂閱者 | 僅能閱讀標籤 |

## Aggregate: Tag（標籤聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | integer | Y | 主鍵（唯讀） | view, edit, embed |
| count | integer | Y | 該標籤下的文章數（唯讀） | view, edit |
| description | string | N | 標籤描述 | view, edit |
| link | URI | Y | 標籤前台 URL（唯讀） | view, edit |
| name | string | Y | 標籤名稱（建立時必填） | view, edit, embed |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| taxonomy | string | Y | 分類法類型（唯讀，固定為 "post_tag"） | view, edit, embed |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | id, count, description, link, name, slug, taxonomy, meta |
| edit | 編輯模式（需認證） | 所有欄位，含可編輯原始值 |
| embed | 嵌入模式（精簡） | id, name, slug, taxonomy, link |

### 與 Category 的差異

| 特性 | Category | Tag |
|------|----------|-----|
| taxonomy 值 | category | post_tag |
| 階層結構 | 支援（有 parent 欄位） | 不支援（無 parent 欄位） |
| 預設行為 | 有預設「未分類」 | 無預設標籤 |

## Commands（命令）

### CreateTag 建立標籤

- **端點**: `POST /wp/v2/tags`
- **認證**: 必須
- **參數**:
  - name (必填)
  - description, slug, meta
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 manage_categories 能力）
  - name 不得為空
- **後置條件**:
  - 標籤已建立
  - slug 自動生成且唯一
  - taxonomy 固定為 "post_tag"
  - count 初始為 0

### UpdateTag 更新標籤

- **端點**: `POST /wp/v2/tags/{id}` 或 `PUT /wp/v2/tags/{id}`
- **認證**: 必須
- **參數**: name, description, slug, meta（皆為可選）
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 manage_categories 能力）
  - 標籤存在
- **後置條件**:
  - 標籤已更新

### DeleteTag 刪除標籤

- **端點**: `DELETE /wp/v2/tags/{id}?force=true`
- **認證**: 必須
- **參數**: force (必須為 true，標籤不支援回收桶)
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需 delete_categories 能力）
  - 標籤存在
  - force=true（必須）
- **後置條件**:
  - 標籤從資料庫中永久移除
  - 相關 term_relationships 一併刪除
  - 相關 term_meta 一併刪除

## Queries（查詢）

### GetTag 取得單一標籤

- **端點**: `GET /wp/v2/tags/{id}`
- **認證**: 可選
- **參數**: context (view/edit/embed)
- **前置條件**:
  - 標籤存在
  - context=edit: 需認證且有 manage_categories 能力

### ListTags 標籤列表

- **端點**: `GET /wp/v2/tags`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page
  - Context: context (view/edit/embed)
  - 篩選: exclude, include, slug, hide_empty, post
  - 搜尋: search
  - 排序: orderby (id/include/name/slug/include_slugs/term_group/description/count), order (asc/desc)

## 業務規則

### R1: Slug 自動生成
- 從 name 自動產生 slug（英文轉 kebab-case）
- slug 重複時自動加數字後綴（my-tag -> my-tag-2）
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列表查詢 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 取得單一 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 建立標籤 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 更新標籤 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除標籤 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R3: 無階層結構
- 標籤是扁平結構，不支援父子關係
- 無 parent 欄位

### R4: hide_empty 篩選
- hide_empty=true: 僅返回 count > 0 的標籤
- 預設 hide_empty=false: 返回所有標籤

### R5: force=true 刪除
- 標籤不支援回收桶機制
- 刪除時必須帶 force=true 參數
- 未帶 force=true 時回傳錯誤

### R6: Context 回應控制
- view（預設）: 回傳標準欄位
- edit: 回傳所有欄位，需認證且有 manage_categories 能力
- embed: 精簡回應，僅含 id, name, slug, taxonomy, link
