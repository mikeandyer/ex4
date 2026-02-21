# 留言管理 (Comments) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/comments/

## Actor（角色）

| 角色 | 說明 | 留言相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有留言操作，管理留言設定 |
| Editor | 編輯 | 審核所有留言（moderate_comments） |
| Author | 作者 | 可在自己文章上留言，無法審核 |
| Contributor | 投稿者 | 可留言，無法審核 |
| Subscriber | 訂閱者 | 可留言（已認證） |
| Anonymous | 匿名訪客 | 可留言（依網站設定） |

## Aggregate: Comment（留言聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 主鍵（唯讀） | view, edit, embed |
| author | UUID (FK→users) | N | 留言者 ID（已認證時自動設定） | view, edit, embed |
| author_email | string | N | 留言者 Email | edit |
| author_ip | string | N | 留言者 IP（唯讀） | edit |
| author_name | string | N | 留言者名稱 | view, edit, embed |
| author_url | URI | N | 留言者網址 | view, edit, embed |
| author_user_agent | string | N | 留言者 User Agent（唯讀） | edit |
| content | object (raw/rendered) | Y | 留言內容 | view, edit |
| date | datetime | N | 留言日期（站台時區） | view, edit, embed |
| date_gmt | datetime | N | 留言日期（GMT） | view, edit |
| link | URI | Y | 留言前台 URL（唯讀） | view, edit |
| parent | UUID | N | 父留言 ID（串聯留言，預設 0） | view, edit, embed |
| post | UUID (FK→posts) | Y | 所屬文章 ID | view, edit |
| status | CommentStatus | Y | 留言狀態 | view, edit |
| type | string | Y | 留言類型（預設 "comment"，唯讀） | view, edit, embed |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，content.rendered，隱藏 author_email/author_ip |
| edit | 編輯模式（需認證） | 所有欄位，含 raw、author_email、author_ip |
| embed | 嵌入模式（精簡） | id, author, author_name, author_url, date, content.rendered, link, parent, type |

### 留言狀態

| 狀態 | 說明 |
|------|------|
| approve (approved/1) | 已核准，公開可見 |
| hold (unapproved/0) | 待審核 |
| spam | 垃圾留言 |
| trash | 已移至回收桶 |

## Commands（命令）

### CreateComment 建立留言

- **端點**: `POST /wp/v2/comments`
- **認證**: 可選（匿名留言依網站設定）
- **參數**:
  - post (必填) — 所屬文章 ID
  - content (必填) — 留言內容
  - author, author_email, author_name, author_url（匿名時需提供）
  - parent — 父留言 ID（串聯留言）
  - status — 留言狀態（僅 Editor+ 可指定）
  - date, date_gmt
  - meta
- **前置條件**:
  - post 必須存在且 comment_status 為 open
  - content 不得為空
  - 匿名留言需提供 author_name 和 author_email
  - parent 若指定必須存在且屬於同一文章
- **後置條件**:
  - 留言已建立
  - 已認證用戶的留言預設狀態為 approve
  - 匿名用戶的留言預設狀態為 hold（待審核）
  - Editor+ 可指定任意狀態

### UpdateComment 更新留言

- **端點**: `POST /wp/v2/comments/{id}` 或 `PUT /wp/v2/comments/{id}`
- **認證**: 必須
- **參數**: content, author_email, author_name, author_url, status, date, date_gmt, meta
- **前置條件**:
  - 用戶已認證
  - 用戶為 Editor+（具備 moderate_comments 能力）
  - 留言存在
- **後置條件**:
  - 留言已更新

### TrashComment 移至回收桶

- **端點**: `DELETE /wp/v2/comments/{id}`（不帶 force=true）
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為 Editor+（具備 moderate_comments 能力）
  - 留言存在
- **後置條件**:
  - 留言狀態變為 trash

### DeleteComment 永久刪除

- **端點**: `DELETE /wp/v2/comments/{id}?force=true`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為 Editor+（具備 moderate_comments 能力）
  - 留言存在
- **後置條件**:
  - 留言從資料庫中永久移除
  - 相關 comment_meta 一併刪除

## Queries（查詢）

### GetComment 取得單一留言

- **端點**: `GET /wp/v2/comments/{id}`
- **認證**: 視留言狀態而定
- **參數**: context (view/edit/embed), password
- **前置條件**:
  - status=approve: 任何人可查看
  - status=hold/spam/trash: 僅 Editor+
  - 密碼保護文章的留言: 需提供文章密碼
  - context=edit: 需認證且為 Editor+

### ListComments 留言列表

- **端點**: `GET /wp/v2/comments`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page, offset
  - Context: context (view/edit/embed)
  - 篩選: author, author_exclude, author_email, post, parent, exclude, include, status, type, search
  - 日期範圍: after, before
  - 排序: orderby (date/date_gmt/id/include/post/parent/type), order (asc/desc)
  - 密碼: password（查詢密碼保護文章的留言）
- **前置條件**:
  - 未認證: 僅返回 status=approve 的留言
  - 已認證 Editor+: 可查看所有狀態的留言
  - status 篩選非 approve 需 Editor+ 認證

## 業務規則

### R1: 匿名留言
- 網站可設定是否允許匿名留言
- 匿名留言需提供 author_name 和 author_email
- 匿名留言預設狀態為 hold（待審核）

### R2: 串聯留言 (Threaded Comments)
- 透過 parent 欄位實現
- parent 必須為同一文章下的已存在留言
- 支援多層嵌套

### R3: 角色權限矩陣

| 操作 | Anonymous | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|-----------|------------|--------|--------|--------------|
| 建立留言 | ✓ (依設定) | ✓ | ✓ | ✓ | ✓ | ✓ |
| 查看 approve 留言 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 查看 hold/spam/trash 留言 | ✗ | ✗ | ✗ | ✗ | ✓ | ✓ |
| 更新留言 | ✗ | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除留言 | ✗ | ✗ | ✗ | ✗ | ✓ | ✓ |
| 審核留言 (變更 status) | ✗ | ✗ | ✗ | ✗ | ✓ | ✓ |

### R4: 留言狀態生命週期

```
                ┌──────────┐
                │   HOLD   │◄─── 匿名留言預設
                │ (待審核) │
                └────┬─────┘
                     │ Editor+ 審核
                     ▼
               ┌──────────┐
               │ APPROVE  │◄─── 已認證用戶留言預設
               │ (已核准) │
               └────┬─────┘
                    │
          ┌─────────┼──────────┐
          ▼         ▼          ▼
    ┌──────────┐ ┌────────┐ ┌──────────┐
    │   SPAM   │ │ TRASH  │ │  HOLD    │
    │ (垃圾)  │ │(回收桶)│ │ (重新待審)│
    └──────────┘ └────┬───┘ └──────────┘
                      │
            ┌─────────┼──────────┐
            ▼                    ▼
      還原（恢復原狀態）    永久刪除（從 DB 移除）
```

### R5: 密碼保護文章的留言
- 查詢密碼保護文章的留言時需提供文章密碼
- Editor+ 無需密碼即可查看

### R6: Context 回應控制
- view（預設）: 回傳 rendered 欄位，隱藏 author_email、author_ip
- edit: 回傳所有欄位含 raw 原始值，需 Editor+ 認證
- embed: 精簡回應，僅含必要欄位
