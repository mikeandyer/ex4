# 文章管理 (Posts) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/posts/

## Actor（角色）

| 角色 | 說明 | 文章相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有文章操作 |
| Editor | 編輯 | 管理所有人的文章，可發布，可設置頂 |
| Author | 作者 | 管理自己的文章，可發布 |
| Contributor | 投稿者 | 管理自己的文章，不可發布（僅 draft/pending） |
| Subscriber | 訂閱者 | 僅能閱讀已發布文章 |

## Aggregate: Post（文章聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 主鍵（唯讀） | view, edit, embed |
| date | datetime | N | 發布日期（站台時區） | view, edit, embed |
| date_gmt | datetime | N | 發布日期（GMT） | view, edit |
| guid | string | Y | 全域唯一識別 URL（唯讀） | view, edit |
| link | URI | Y | 文章前台 URL（唯讀） | view, edit, embed |
| modified | datetime | Y | 最後修改日期（唯讀） | view, edit |
| modified_gmt | datetime | Y | 最後修改日期 GMT（唯讀） | view, edit |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| status | PostStatus | Y | 狀態（預設 DRAFT） | view, edit |
| type | PostType | Y | 文章類型（唯讀，預設 POST） | view, edit, embed |
| password | string | N | 密碼保護 | edit |
| permalink_template | string | N | URL 模板（唯讀） | edit |
| generated_slug | string | N | 自動生成的 slug（唯讀） | edit |
| title | object (raw/rendered) | Y | 標題 | view, edit, embed |
| content | object (raw/rendered/protected) | N | 內容 | view, edit |
| excerpt | object (raw/rendered/protected) | N | 摘要 | view, edit, embed |
| author | UUID (FK→users) | Y | 作者 | view, edit, embed |
| featured_media | UUID | N | 特色圖片 ID | view, edit, embed |
| comment_status | open/closed | Y | 留言狀態（預設 OPEN） | view, edit |
| ping_status | open/closed | Y | Pingback 狀態（預設 OPEN） | view, edit |
| sticky | boolean | Y | 置頂文章（預設 false） | view, edit |
| template | string | N | 主題模板檔案 | view, edit |
| format | PostFormat | Y | 文章格式（預設 STANDARD） | view, edit |
| meta | object | N | 自訂中繼資料 | view, edit |
| categories | array(UUID) | N | 分類 term ID 陣列 | view, edit |
| tags | array(UUID) | N | 標籤 term ID 陣列 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，title.rendered, content.rendered |
| edit | 編輯模式（需認證） | 所有欄位，含 raw 原始值、password、permalink_template |
| embed | 嵌入模式（精簡） | id, date, slug, type, link, title.rendered, excerpt.rendered, author, featured_media |

### 狀態生命週期

```
                 ┌──────────┐
                 │  DRAFT   │◄─── 建立文章（預設）
                 └────┬─────┘
                      │
          ┌───────────┼───────────┐
          ▼           ▼           ▼
    ┌──────────┐ ┌─────────┐ ┌─────────┐
    │ PENDING  │ │ PUBLISH │ │ FUTURE  │
    │ (待審核) │ │ (已發布)│ │ (排程)  │
    └────┬─────┘ └────┬────┘ └────┬────┘
         │            │           │
         ▼            │           ▼
    ┌──────────┐      │     ┌─────────┐
    │ PUBLISH  │      │     │ PUBLISH │ ← 到達排程時間自動發布
    └────┬─────┘      │     └────┬────┘
         │            │          │
         └────────────┼──────────┘
                      ▼
                ┌──────────┐
                │  TRASH   │ ← 任何狀態均可移至回收桶
                └────┬─────┘
                     │
           ┌─────────┼──────────┐
           ▼                    ▼
     還原（恢復為 DRAFT）  永久刪除（從 DB 移除）
```

### 特殊狀態：PRIVATE

- 獨立於上述流程
- 僅 Editor+ 可查看
- 作者或 Editor+ 可將任何文章設為 PRIVATE

### 文章格式 (Post Format)

| 格式 | 說明 |
|------|------|
| standard | 標準文章（預設） |
| aside | 簡短筆記，無標題 |
| chat | 聊天記錄格式 |
| gallery | 圖片集 |
| link | 外部連結 |
| image | 單張圖片 |
| quote | 引用文字 |
| status | 短狀態更新 |
| video | 影片內容 |
| audio | 音訊內容 |

## Commands（命令）

### CreatePost 建立文章

- **端點**: `POST /api/posts`
- **認證**: 必須
- **參數**:
  - title (必填), content, excerpt, slug
  - status, password, date, date_gmt
  - author (Editor+ 可指定他人)
  - featured_media, comment_status, ping_status
  - format, meta, sticky, template
  - categories (term ID 陣列), tags (term ID 陣列)
- **前置條件**:
  - 用戶已認證
  - 角色為 Contributor 以上
  - title 不得為空
  - Contributor 只能設定 status 為 draft 或 pending
  - status=future 時 date/date_gmt 為必填
  - 只有 Editor+ 可設定 sticky=true
  - 只有 Editor+ 可透過 author 欄位指定他人為作者
- **後置條件**:
  - 文章已建立，狀態為指定值（預設 DRAFT）
  - slug 自動生成且唯一
  - date 在 status=publish 時自動設為當前時間
  - categories/tags 關聯已建立

### UpdatePost 更新文章

- **端點**: `POST /api/posts/{id}` 或 `PUT /api/posts/{id}`
- **認證**: 必須
- **參數**: 同 CreatePost（皆為可選）
- **前置條件**:
  - 用戶已認證
  - 用戶為文章作者或 Editor+
  - 文章存在
  - Contributor 不能將 status 改為 publish/private
  - 只有 Editor+ 可變更 sticky
  - 只有 Editor+ 可變更 author
- **後置條件**:
  - 文章已更新
  - modified / modified_gmt 已更新
  - categories/tags 關聯已更新（若有傳入）

### TrashPost 移至回收桶

- **端點**: `DELETE /api/posts/{id}`（不帶 force=true）
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為文章作者或 Editor+
  - 文章存在
- **後置條件**:
  - 文章狀態變為 TRASH

### DeletePost 永久刪除

- **端點**: `DELETE /api/posts/{id}?force=true`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為文章作者或 Editor+
  - 文章存在
- **後置條件**:
  - 文章從資料庫中永久移除
  - 相關 term_relationships 一併刪除
  - 相關 post_meta 一併刪除

### RestorePost 從回收桶還原

- **端點**: `POST /api/posts/{id}/restore`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為文章作者或 Editor+
  - 文章存在且狀態為 TRASH
- **後置條件**:
  - 文章狀態恢復為 DRAFT

## Queries（查詢）

### GetPost 取得單一文章

- **端點**: `GET /api/posts/{id}`
- **認證**: 視文章狀態而定
- **參數**: context (view/edit/embed), password
- **前置條件**:
  - status=PUBLISH: 任何人可查看
  - status=DRAFT/PENDING: 僅作者本人或 Editor+
  - status=PRIVATE: 僅 Editor+
  - status=TRASH: 僅作者本人或 Editor+
  - 密碼保護: 需提供正確密碼（或為作者/Editor+）
  - context=edit: 需認證且有編輯權限

### ListPosts 文章列表

- **端點**: `GET /api/posts`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page, offset
  - Context: context (view/edit/embed)
  - 篩選: author, author_exclude, status, include, exclude, slug, sticky
  - 日期範圍: after, before, modified_after, modified_before
  - 搜尋: search, search_columns
  - 排序: orderby (author/date/id/include/modified/parent/relevance/slug/include_slugs/title), order (asc/desc)
  - 分類法: categories, categories_exclude, tags, tags_exclude, tax_relation (AND/OR)
- **前置條件**:
  - 未認證: 僅返回 status=PUBLISH 的文章
  - 已認證 Author: 可查看自己的所有狀態文章 + 所有 PUBLISH 文章
  - 已認證 Editor+: 可查看所有狀態的文章
  - status 篩選非 publish 需認證
  - context=edit 需認證

## 業務規則

### R1: Slug 自動生成
- 從 title 自動產生 slug（英文轉 kebab-case，中文可用拼音或 hash）
- slug 重複時自動加數字後綴（my-post → my-post-2）
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 建立文章 | ✗ | ✓ (draft/pending) | ✓ | ✓ | ✓ |
| 發布文章 | ✗ | ✗ | ✓ (自己的) | ✓ | ✓ |
| 更新他人文章 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除他人文章 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 查看 draft | ✗ | 自己的 | 自己的 | ✓ | ✓ |
| 查看 private | ✗ | ✗ | ✗ | ✓ | ✓ |
| 設定 sticky | ✗ | ✗ | ✗ | ✓ | ✓ |
| 指定他人為作者 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R3: 置頂文章 (Sticky)
- 只有 Editor+ 可設定/取消置頂
- 置頂文章在列表查詢中可透過 sticky=true 篩選
- 置頂不影響文章狀態

### R4: 文章格式 (Format)
- 10 種格式：standard, aside, chat, gallery, link, image, quote, status, video, audio
- 格式僅影響前端呈現方式，不影響 API 行為
- 預設為 standard

### R5: 分類法關聯 (Taxonomy)
- 建立/更新文章時可傳入 categories 和 tags 陣列
- categories: 陣列內為 term ID，對應 terms 表中 taxonomy=CATEGORY 的記錄
- tags: 陣列內為 term ID，對應 terms 表中 taxonomy=TAG 的記錄
- 更新時傳入的陣列會取代現有關聯（非追加）
- 刪除文章時一併移除 term_relationships

### R6: Context 回應控制
- view（預設）: 回傳 rendered 欄位，隱藏 raw 和敏感欄位
- edit: 回傳所有欄位含 raw 原始值，需認證且有編輯權限
- embed: 精簡回應，僅含必要欄位，適用於嵌入場景

### R7: Ping Status
- 控制是否接受 pingback/trackback
- 預設 OPEN
- 可在建立/更新時設定
