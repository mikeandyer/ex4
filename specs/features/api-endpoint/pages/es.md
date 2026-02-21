# 頁面管理 (Pages) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/pages/

## Actor（角色）

| 角色 | 說明 | 頁面相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有頁面操作 |
| Editor | 編輯 | 管理所有人的頁面，可發布 |
| Author | 作者 | 管理自己的頁面，可發布 |
| Contributor | 投稿者 | 管理自己的頁面，不可發布（僅 draft/pending） |
| Subscriber | 訂閱者 | 僅能閱讀已發布頁面 |

## Aggregate: Page（頁面聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 主鍵（唯讀） | view, edit, embed |
| date | datetime | N | 發布日期（站台時區） | view, edit, embed |
| date_gmt | datetime | N | 發布日期（GMT） | view, edit |
| guid | string | Y | 全域唯一識別 URL（唯讀） | view, edit |
| link | URI | Y | 頁面前台 URL（唯讀） | view, edit, embed |
| modified | datetime | Y | 最後修改日期（唯讀） | view, edit |
| modified_gmt | datetime | Y | 最後修改日期 GMT（唯讀） | view, edit |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| status | PageStatus | Y | 狀態（預設 DRAFT） | view, edit |
| type | PostType | Y | 內容類型（唯讀，預設 PAGE） | view, edit, embed |
| password | string | N | 密碼保護 | edit |
| permalink_template | string | N | URL 模板（唯讀） | edit |
| generated_slug | string | N | 自動生成的 slug（唯讀） | edit |
| parent | UUID | N | 父頁面 ID（階層式結構） | view, edit |
| title | object (raw/rendered) | Y | 標題 | view, edit, embed |
| content | object (raw/rendered/protected) | N | 內容 | view, edit |
| excerpt | object (raw/rendered/protected) | N | 摘要 | view, edit, embed |
| author | UUID (FK→users) | Y | 作者 | view, edit, embed |
| featured_media | UUID | N | 特色圖片 ID | view, edit, embed |
| comment_status | open/closed | Y | 留言狀態（預設 OPEN） | view, edit |
| ping_status | open/closed | Y | Pingback 狀態（預設 OPEN） | view, edit |
| menu_order | integer | Y | 選單排序順序（預設 0） | view, edit |
| template | string | N | 主題模板檔案 | view, edit |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，title.rendered, content.rendered |
| edit | 編輯模式（需認證） | 所有欄位，含 raw 原始值、password、permalink_template |
| embed | 嵌入模式（精簡） | id, date, slug, type, link, title.rendered, excerpt.rendered, author, featured_media |

### 狀態生命週期

```
                ┌──────────┐
                │  DRAFT   │◄─── 建立頁面（預設）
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
- 作者或 Editor+ 可將任何頁面設為 PRIVATE

### 頁面與文章的關鍵差異

| 特性 | 頁面 (Page) | 文章 (Post) |
|------|------------|------------|
| 階層結構 | 支援（parent 欄位） | 不支援 |
| 選單排序 | 支援（menu_order 欄位） | 不支援 |
| 模板 | 支援（template 欄位） | 支援 |
| 分類 (Categories) | 不支援 | 支援 |
| 標籤 (Tags) | 不支援 | 支援 |
| 文章格式 (Format) | 不支援 | 支援 |
| 置頂 (Sticky) | 不支援 | 支援 |

## Commands（命令）

### CreatePage 建立頁面

- **端點**: `POST /api/pages`
- **認證**: 必須
- **參數**:
  - title (必填), content, excerpt, slug
  - status, password, date, date_gmt
  - author (Editor+ 可指定他人)
  - featured_media, comment_status, ping_status
  - parent (父頁面 ID), menu_order, template
  - meta
- **前置條件**:
  - 用戶已認證
  - 角色為 Contributor 以上
  - title 不得為空
  - Contributor 只能設定 status 為 draft 或 pending
  - status=future 時 date/date_gmt 為必填
  - 只有 Editor+ 可透過 author 欄位指定他人為作者
  - parent 必須為已存在的頁面 ID（若有指定）
- **後置條件**:
  - 頁面已建立，狀態為指定值（預設 DRAFT）
  - slug 自動生成且唯一
  - date 在 status=publish 時自動設為當前時間
  - menu_order 預設為 0

### UpdatePage 更新頁面

- **端點**: `POST /api/pages/{id}` 或 `PUT /api/pages/{id}`
- **認證**: 必須
- **參數**: 同 CreatePage（皆為可選）
- **前置條件**:
  - 用戶已認證
  - 用戶為頁面作者或 Editor+
  - 頁面存在
  - Contributor 不能將 status 改為 publish/private
  - 只有 Editor+ 可變更 author
  - parent 不可設為自身（避免循環）
- **後置條件**:
  - 頁面已更新
  - modified / modified_gmt 已更新

### TrashPage 移至回收桶

- **端點**: `DELETE /api/pages/{id}`（不帶 force=true）
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為頁面作者或 Editor+
  - 頁面存在
- **後置條件**:
  - 頁面狀態變為 TRASH

### DeletePage 永久刪除

- **端點**: `DELETE /api/pages/{id}?force=true`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為頁面作者或 Editor+
  - 頁面存在
- **後置條件**:
  - 頁面從資料庫中永久移除
  - 相關 post_meta 一併刪除
  - 子頁面的 parent 設為 0（無父頁面）

### RestorePage 從回收桶還原

- **端點**: `POST /api/pages/{id}/restore`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為頁面作者或 Editor+
  - 頁面存在且狀態為 TRASH
- **後置條件**:
  - 頁面狀態恢復為 DRAFT

## Queries（查詢）

### GetPage 取得單一頁面

- **端點**: `GET /api/pages/{id}`
- **認證**: 視頁面狀態而定
- **參數**: context (view/edit/embed), password
- **前置條件**:
  - status=PUBLISH: 任何人可查看
  - status=DRAFT/PENDING: 僅作者本人或 Editor+
  - status=PRIVATE: 僅 Editor+
  - status=TRASH: 僅作者本人或 Editor+
  - 密碼保護: 需提供正確密碼（或為作者/Editor+）
  - context=edit: 需認證且有編輯權限

### ListPages 頁面列表

- **端點**: `GET /api/pages`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page, offset
  - Context: context (view/edit/embed)
  - 篩選: author, author_exclude, status, include, exclude, slug, parent, parent_exclude, menu_order
  - 日期範圍: after, before, modified_after, modified_before
  - 搜尋: search, search_columns
  - 排序: orderby (author/date/id/include/modified/parent/relevance/slug/include_slugs/title/menu_order), order (asc/desc)
- **前置條件**:
  - 未認證: 僅返回 status=PUBLISH 的頁面
  - 已認證 Author: 可查看自己的所有狀態頁面 + 所有 PUBLISH 頁面
  - 已認證 Editor+: 可查看所有狀態的頁面
  - status 篩選非 publish 需認證
  - context=edit 需認證

## 業務規則

### R1: Slug 自動生成
- 從 title 自動產生 slug（英文轉 kebab-case，中文可用拼音或 hash）
- slug 重複時自動加數字後綴（my-page → my-page-2）
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 建立頁面 | ✗ | ✓ (draft/pending) | ✓ | ✓ | ✓ |
| 發布頁面 | ✗ | ✗ | ✓ (自己的) | ✓ | ✓ |
| 更新他人頁面 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除他人頁面 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 查看 draft | ✗ | 自己的 | 自己的 | ✓ | ✓ |
| 查看 private | ✗ | ✗ | ✗ | ✓ | ✓ |
| 指定他人為作者 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R3: 頁面階層 (Hierarchy)
- 頁面支援透過 parent 欄位建立父子階層
- parent 必須為已存在的頁面 ID
- parent 不可設為自身（避免循環參照）
- 永久刪除父頁面時，子頁面的 parent 自動設為 0
- 階層深度無限制

### R4: 選單排序 (Menu Order)
- menu_order 為整數，預設 0
- 數值越小排越前面
- 可在列表查詢中使用 orderby=menu_order 排序
- 建立/更新頁面時可指定 menu_order

### R5: 頁面模板 (Template)
- 可指定主題提供的頁面模板
- 模板必須為主題中已註冊的有效模板
- 預設為空字串（使用預設模板）

### R6: Context 回應控制
- view（預設）: 回傳 rendered 欄位，隱藏 raw 和敏感欄位
- edit: 回傳所有欄位含 raw 原始值，需認證且有編輯權限
- embed: 精簡回應，僅含必要欄位，適用於嵌入場景

### R7: Ping Status
- 控制是否接受 pingback/trackback
- 預設 OPEN
- 可在建立/更新時設定
