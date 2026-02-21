# 文章狀態管理 (Post Statuses) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/post-statuses/

## Actor（角色）

| 角色 | 說明 | 文章狀態相關能力 |
|------|------|-----------------|
| Administrator | 系統管理員 | 查看所有狀態，含 edit context 和私有狀態 |
| Editor | 編輯 | 查看所有狀態，含 edit context 和私有狀態 |
| Author | 作者 | 查看公開狀態和部分私有狀態 |
| Contributor | 投稿者 | 查看公開狀態和部分私有狀態 |
| Subscriber | 訂閱者 | 僅查看公開狀態 |

## Aggregate: PostStatus（文章狀態聚合）

### 屬性

| 欄位 | 型別 | 說明 | Context |
|------|------|------|---------|
| name | string | 狀態顯示名稱 | view, edit |
| slug | string | 狀態代稱（唯一識別） | view, edit |
| public | boolean | 是否為公開狀態 | view, edit |
| queryable | boolean | 是否可用於查詢篩選 | view, edit |
| date_floating | boolean | 日期是否浮動（不固定） | view, edit |
| private | boolean | 是否為私有狀態 | edit |
| protected | boolean | 是否為受保護狀態 | edit |
| show_in_list | boolean | 是否顯示在列表中 | edit |

### 內建文章狀態

| slug | name | public | queryable | date_floating | 說明 |
|------|------|--------|-----------|--------------|------|
| publish | Published | true | true | false | 已發布 |
| future | Scheduled | false | false | false | 排程發布 |
| draft | Draft | false | false | true | 草稿 |
| pending | Pending | false | false | true | 待審核 |
| private | Private | false | false | false | 私密 |
| trash | Trash | false | false | false | 回收桶 |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | name, slug, public, queryable, date_floating |
| edit | 編輯模式（需認證） | 所有欄位，含 private, protected, show_in_list |

## Queries（查詢）

### ListPostStatuses 文章狀態列表

- **端點**: `GET /wp/v2/statuses`
- **認證**: 可選
- **參數**:
  - context (view/edit)
- **前置條件**:
  - 未認證：僅返回公開狀態（publish）
  - 已認證：返回更多狀態（依角色權限）
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳文章狀態物件集合（以 slug 為 key 的 object）

### GetPostStatus 取得單一文章狀態

- **端點**: `GET /wp/v2/statuses/<status>`
- **認證**: 視狀態而定
- **參數**: context (view/edit)
- **前置條件**:
  - 文章狀態 slug 存在
  - 公開狀態（publish）無需認證
  - 非公開狀態需認證
  - context=edit 需認證且有相應權限
- **後置條件**:
  - 回傳單一文章狀態物件

## 業務規則

### R1: 認證影響可見範圍
- 未認證用戶僅能看到 public=true 的狀態（即 publish）
- 已認證且具有 edit_posts 能力的用戶可看到更多狀態（draft, pending, private, future, trash）

### R2: 日期浮動 (date_floating)
- draft 和 pending 狀態的文章日期為浮動（date_floating=true）
- 其他狀態的文章日期為固定

### R3: Context 控制
- view context 不回傳 private, protected, show_in_list 欄位
- edit context 回傳所有欄位，需認證
