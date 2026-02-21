# 可重複使用區塊管理 (Blocks) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/blocks/

## Actor（角色）

| 角色 | 說明 | 區塊相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有區塊操作 |
| Editor | 編輯 | 管理所有人的區塊，可發布 |
| Author | 作者 | 無法建立或管理區塊（需 edit_posts on wp_block） |
| Contributor | 投稿者 | 無法建立或管理區塊 |
| Subscriber | 訂閱者 | 無法存取區塊 |

## Aggregate: Block（可重複使用區塊聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 主鍵（唯讀） | view, edit, embed |
| date | datetime | N | 發布日期（站台時區） | view, edit |
| date_gmt | datetime | N | 發布日期（GMT） | view, edit |
| guid | string | Y | 全域唯一識別 URL（唯讀） | view, edit |
| link | URI | Y | 區塊前台 URL（唯讀） | view, edit, embed |
| modified | datetime | Y | 最後修改日期（唯讀） | view, edit |
| modified_gmt | datetime | Y | 最後修改日期 GMT（唯讀） | view, edit |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| status | BlockStatus | Y | 狀態（預設 DRAFT） | view, edit |
| type | string | Y | 類型（唯讀，固定為 "wp_block"） | view, edit, embed |
| password | string | N | 密碼保護 | edit |
| title | object (raw/rendered) | Y | 區塊標題 | view, edit, embed |
| content | object (raw/rendered/protected) | N | 區塊內容（block markup） | view, edit |
| meta | object | N | 自訂中繼資料 | view, edit |
| template | string | N | 主題模板檔案 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，title.rendered, content.rendered |
| edit | 編輯模式（需認證） | 所有欄位，含 raw 原始值、password |
| embed | 嵌入模式（精簡） | id, date, slug, type, link, title.rendered |

### 狀態生命週期

```
                ┌──────────┐
                │  DRAFT   │◄─── 建立區塊（預設）
                └────┬─────┘
                     │
         ┌───────────┼───────────┐
         ▼           ▼           ▼
   ┌──────────┐ ┌─────────┐ ┌─────────┐
   │ PENDING  │ │ PUBLISH │ │ FUTURE  │
   │ (待審核) │ │ (已發布)│ │ (排程)  │
   └──────────┘ └────┬────┘ └─────────┘
                     │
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
- Editor+ 可將任何區塊設為 PRIVATE

## Commands（命令）

### CreateBlock 建立區塊

- **端點**: `POST /wp/v2/blocks`
- **認證**: 必須
- **參數**:
  - title (必填), content, slug
  - status, password, date, date_gmt
  - meta, template
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上（需具備 edit_posts on wp_block 能力）
  - title 不得為空
- **後置條件**:
  - 區塊已建立，狀態為指定值（預設 DRAFT）
  - type 固定為 "wp_block"
  - slug 自動生成且唯一

### UpdateBlock 更新區塊

- **端點**: `POST /wp/v2/blocks/{id}` 或 `PUT /wp/v2/blocks/{id}`
- **認證**: 必須
- **參數**: 同 CreateBlock（皆為可選）
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上
  - 區塊存在
- **後置條件**:
  - 區塊已更新
  - modified / modified_gmt 已更新

### TrashBlock 移至回收桶

- **端點**: `DELETE /wp/v2/blocks/{id}`（不帶 force=true）
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上
  - 區塊存在
- **後置條件**:
  - 區塊狀態變為 TRASH

### DeleteBlock 永久刪除

- **端點**: `DELETE /wp/v2/blocks/{id}?force=true`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 角色為 Editor 以上
  - 區塊存在
- **後置條件**:
  - 區塊從資料庫中永久移除
  - 相關 post_meta 一併刪除

## Queries（查詢）

### GetBlock 取得單一區塊

- **端點**: `GET /wp/v2/blocks/{id}`
- **認證**: 視區塊狀態而定
- **參數**: context (view/edit/embed), password
- **前置條件**:
  - status=PUBLISH: 需認證且角色為 Editor+（區塊主要為內部使用）
  - status=DRAFT/PENDING/PRIVATE/TRASH: 需認證且角色為 Editor+
  - context=edit: 需認證且有編輯權限

### ListBlocks 區塊列表

- **端點**: `GET /wp/v2/blocks`
- **認證**: 必須（需 Editor+ 權限）
- **參數**:
  - 分頁: page, per_page
  - Context: context (view/edit/embed)
  - 篩選: status, search
  - 排序: orderby (author/date/id/modified/slug/title/relevance), order (asc/desc)
- **前置條件**:
  - 用戶已認證且角色為 Editor+
  - 預設僅返回 status=PUBLISH 的區塊

## 業務規則

### R1: Slug 自動生成
- 從 title 自動產生 slug
- slug 重複時自動加數字後綴
- 可透過 slug 欄位自訂覆蓋

### R2: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 列表區塊 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 建立區塊 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 更新區塊 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除區塊 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 查看區塊 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R3: 區塊類型
- type 固定為 "wp_block"，不可變更
- 區塊內容為 block markup，可包含任何有效的 Gutenberg block 語法

### R4: Context 回應控制
- view（預設）: 回傳 rendered 欄位，隱藏 raw 和敏感欄位
- edit: 回傳所有欄位含 raw 原始值，需認證且有編輯權限
- embed: 精簡回應，僅含必要欄位
