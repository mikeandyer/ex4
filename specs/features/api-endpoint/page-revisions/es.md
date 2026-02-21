# 頁面修訂版本 (Page Revisions) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/page-revisions/

## Actor（角色）

| 角色 | 說明 | 修訂版本相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 所有頁面修訂版本操作 |
| Editor | 編輯 | 管理所有人的頁面修訂版本 |
| Author | 作者 | 管理自己頁面的修訂版本 |
| Contributor | 投稿者 | 無法存取修訂版本（無法編輯已發布頁面） |
| Subscriber | 訂閱者 | 無法存取修訂版本 |

## Aggregate: Page Revision（頁面修訂版本聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 修訂版本主鍵（唯讀） | view, edit, embed |
| author | UUID (FK→users) | Y | 修訂版本作者 | view, edit, embed |
| date | datetime | Y | 修訂日期（站台時區） | view, edit, embed |
| date_gmt | datetime | Y | 修訂日期（GMT） | view, edit |
| guid | string | Y | 全域唯一識別 URL（唯讀） | view, edit |
| modified | datetime | Y | 最後修改日期（唯讀） | view, edit |
| modified_gmt | datetime | Y | 最後修改日期 GMT（唯讀） | view, edit |
| parent | UUID (FK→pages) | Y | 父頁面 ID | view, edit, embed |
| slug | string | Y | 網址代稱 | view, edit, embed |
| title | object (raw/rendered) | Y | 標題 | view, edit, embed |
| content | object (raw/rendered) | N | 內容 | view, edit |
| excerpt | object (raw/rendered) | N | 摘要 | view, edit, embed |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，title.rendered, content.rendered, excerpt.rendered |
| edit | 編輯模式（需認證） | 所有欄位，含 raw 原始值 |
| embed | 嵌入模式（精簡） | id, author, date, parent, slug, title.rendered, excerpt.rendered |

## Commands（命令）

### CreateAutosave 建立自動儲存

- **端點**: `POST /wp/v2/pages/{parent}/autosaves`
- **認證**: 必須
- **參數**:
  - parent (必填，路徑參數): 父頁面 ID
  - title (可選): 修訂標題
  - content (可選): 修訂內容
  - excerpt (可選): 修訂摘要
  - author (可選): 修訂作者
- **前置條件**:
  - 用戶已認證
  - 用戶為父頁面作者或 Editor+
  - 父頁面存在
- **後置條件**:
  - 自動儲存修訂版本已建立
  - 若已有該用戶的自動儲存，覆蓋舊的自動儲存

### DeleteRevision 刪除修訂版本

- **端點**: `DELETE /wp/v2/pages/{parent}/revisions/{id}?force=true`
- **認證**: 必須
- **參數**:
  - parent (必填，路徑參數): 父頁面 ID
  - id (必填，路徑參數): 修訂版本 ID
  - force (必填): 必須為 true（修訂版本不支援回收桶）
- **前置條件**:
  - 用戶已認證
  - 用戶為父頁面作者或 Editor+
  - 父頁面存在
  - 修訂版本存在且屬於該父頁面
  - force=true（修訂版本無法移至回收桶）
- **後置條件**:
  - 修訂版本已從資料庫中永久移除

## Queries（查詢）

### ListRevisions 修訂版本列表

- **端點**: `GET /wp/v2/pages/{parent}/revisions`
- **認證**: 必須
- **參數**:
  - parent (必填，路徑參數): 父頁面 ID
  - context (view/edit/embed): 回應格式
  - page, per_page, offset: 分頁
  - search: 搜尋
  - exclude, include: ID 篩選
  - order (asc/desc): 排序方向（預設 desc）
  - orderby (date/id/include/relevance/slug): 排序欄位（預設 date）
- **前置條件**:
  - 用戶已認證
  - 用戶為父頁面作者或 Editor+
  - 父頁面存在
- **後置條件**:
  - 回傳該父頁面的修訂版本列表
  - 預設依日期降序排列

### GetRevision 取得單一修訂版本

- **端點**: `GET /wp/v2/pages/{parent}/revisions/{id}`
- **認證**: 必須
- **參數**:
  - parent (必填，路徑參數): 父頁面 ID
  - id (必填，路徑參數): 修訂版本 ID
  - context (view/edit/embed): 回應格式
- **前置條件**:
  - 用戶已認證
  - 用戶為父頁面作者或 Editor+
  - 父頁面存在
  - 修訂版本存在且屬於該父頁面

## 業務規則

### R1: 認證必要

- 所有修訂版本操作均需認證
- 需具備父頁面的 edit 權限

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列出修訂版本 | ✗ | ✗ | ✓ (自己的頁面) | ✓ | ✓ |
| 取得修訂版本 | ✗ | ✗ | ✓ (自己的頁面) | ✓ | ✓ |
| 建立自動儲存 | ✗ | ✗ | ✓ (自己的頁面) | ✓ | ✓ |
| 刪除修訂版本 | ✗ | ✗ | ✓ (自己的頁面) | ✓ | ✓ |

### R3: 強制永久刪除

- 修訂版本不支援回收桶機制
- 刪除時必須帶 force=true 參數
- 不帶 force=true 會回傳錯誤

### R4: 自動儲存覆蓋

- 每位用戶對每個父頁面僅保留一份自動儲存
- 新的自動儲存會覆蓋該用戶先前的自動儲存
- 自動儲存不影響父頁面的實際內容

### R5: 父頁面關聯

- 修訂版本必須屬於一個父頁面
- 父頁面刪除時，相關修訂版本一併移除
- 修訂版本的 parent 欄位為唯讀
