# 媒體管理 (Media) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/media/

## Actor（角色）

| 角色 | 說明 | 媒體相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | 所有媒體操作 |
| Editor | 編輯 | 管理所有人的媒體，可上傳、編輯、刪除 |
| Author | 作者 | 上傳媒體，管理自己的媒體 |
| Contributor | 投稿者 | 無法上傳媒體（無 upload_files 能力） |
| Subscriber | 訂閱者 | 僅能查看已發布的媒體 |

## Aggregate: Media（媒體聚合）

### 屬性

| 欄位 | 型別 | 必填 | 說明 | Context |
|------|------|------|------|---------|
| id | UUID | Y | 主鍵（唯讀） | view, edit, embed |
| date | datetime | N | 上傳日期（站台時區） | view, edit, embed |
| date_gmt | datetime | N | 上傳日期（GMT） | view, edit |
| guid | string | Y | 全域唯一識別 URL（唯讀） | view, edit |
| link | URI | Y | 媒體前台 URL（唯讀） | view, edit, embed |
| modified | datetime | Y | 最後修改日期（唯讀） | view, edit |
| modified_gmt | datetime | Y | 最後修改日期 GMT（唯讀） | view, edit |
| slug | string (unique) | Y | 網址代稱，自動生成 | view, edit, embed |
| status | string | Y | 狀態（預設 inherit） | view, edit |
| type | string | Y | 類型（固定為 "attachment"，唯讀） | view, edit, embed |
| title | object (raw/rendered) | N | 媒體標題 | view, edit, embed |
| author | UUID (FK→users) | Y | 上傳者 | view, edit, embed |
| comment_status | open/closed | Y | 留言狀態 | view, edit |
| ping_status | open/closed | Y | Pingback 狀態 | view, edit |
| alt_text | string | N | 替代文字（圖片 SEO/無障礙） | view, edit, embed |
| caption | object (raw/rendered) | N | 說明文字 | view, edit, embed |
| description | object (raw/rendered) | N | 詳細描述 | view, edit |
| media_type | MediaType | Y | 媒體類型（唯讀） | view, edit, embed |
| mime_type | string | Y | MIME 類型（唯讀） | view, edit, embed |
| media_details | object | Y | 媒體細節（尺寸、檔案資訊，唯讀） | view, edit, embed |
| source_url | URI | Y | 媒體原始檔案 URL（唯讀） | view, edit, embed |
| post | UUID (FK→posts) | N | 附加到的文章 ID | view, edit |
| meta | object | N | 自訂中繼資料 | view, edit |

### Context 回應範圍

| Context | 說明 | 包含欄位 |
|---------|------|---------|
| view | 公開讀取（預設） | 基本欄位，title.rendered, caption.rendered |
| edit | 編輯模式（需認證） | 所有欄位，含 raw 原始值 |
| embed | 嵌入模式（精簡） | id, date, slug, type, link, title.rendered, author, alt_text, caption.rendered, media_type, mime_type, media_details, source_url |

### 媒體類型 (MediaType)

| 類型 | 說明 | 常見 MIME 類型 |
|------|------|---------------|
| image | 圖片 | image/jpeg, image/png, image/gif, image/webp |
| video | 影片 | video/mp4, video/webm, video/ogg |
| audio | 音訊 | audio/mpeg, audio/ogg, audio/wav |
| application | 應用程式檔案 | application/pdf, application/zip |
| text | 文字檔案 | text/plain, text/csv |

### media_details 結構（圖片範例）

```json
{
  "width": 1920,
  "height": 1080,
  "file": "2026/01/photo.jpg",
  "filesize": 245760,
  "sizes": {
    "thumbnail": {
      "file": "photo-150x150.jpg",
      "width": 150,
      "height": 150,
      "mime_type": "image/jpeg",
      "source_url": "https://example.com/wp-content/uploads/2026/01/photo-150x150.jpg"
    },
    "medium": {
      "file": "photo-300x169.jpg",
      "width": 300,
      "height": 169,
      "mime_type": "image/jpeg",
      "source_url": "https://example.com/wp-content/uploads/2026/01/photo-300x169.jpg"
    },
    "full": {
      "file": "photo.jpg",
      "width": 1920,
      "height": 1080,
      "mime_type": "image/jpeg",
      "source_url": "https://example.com/wp-content/uploads/2026/01/photo.jpg"
    }
  },
  "image_meta": {
    "aperture": "0",
    "camera": "",
    "created_timestamp": "0",
    "focal_length": "0",
    "iso": "0",
    "orientation": "0"
  }
}
```

## Commands（命令）

### CreateMedia 上傳媒體

- **端點**: `POST /wp/v2/media`
- **認證**: 必須
- **參數**:
  - file (必填) — 上傳的檔案（multipart/form-data）
  - title — 媒體標題
  - alt_text — 替代文字
  - caption — 說明文字
  - description — 詳細描述
  - post — 附加到的文章 ID
  - author (Editor+ 可指定他人)
  - comment_status, ping_status
  - status
  - meta
- **前置條件**:
  - 用戶已認證
  - 角色為 Author 以上（具備 upload_files 能力）
  - 檔案大小不超過系統限制
  - 檔案 MIME 類型為允許的類型
- **後置條件**:
  - 媒體已上傳並建立記錄
  - media_type 根據 MIME 類型自動判定
  - media_details 自動生成（圖片含尺寸資訊）
  - source_url 自動生成
  - slug 自動生成

### UpdateMedia 更新媒體

- **端點**: `POST /wp/v2/media/{id}` 或 `PUT /wp/v2/media/{id}`
- **認證**: 必須
- **參數**: title, alt_text, caption, description, post, author, comment_status, ping_status, status, meta
- **前置條件**:
  - 用戶已認證
  - 用戶為媒體上傳者或 Editor+
  - 媒體存在
- **後置條件**:
  - 媒體資訊已更新
  - modified / modified_gmt 已更新

### TrashMedia 移至回收桶

- **端點**: `DELETE /wp/v2/media/{id}`（不帶 force=true）
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為媒體上傳者或 Editor+
  - 媒體存在
- **後置條件**:
  - 媒體狀態變為 trash

### DeleteMedia 永久刪除

- **端點**: `DELETE /wp/v2/media/{id}?force=true`
- **認證**: 必須
- **前置條件**:
  - 用戶已認證
  - 用戶為媒體上傳者或 Editor+
  - 媒體存在
- **後置條件**:
  - 媒體從資料庫中永久移除
  - 實體檔案從磁碟移除
  - 相關 post_meta 一併刪除

## Queries（查詢）

### GetMedia 取得單一媒體

- **端點**: `GET /wp/v2/media/{id}`
- **認證**: 視媒體狀態而定
- **參數**: context (view/edit/embed)
- **前置條件**:
  - status=inherit（附加到已發布文章）或獨立媒體: 任何人可查看
  - status=private/trash: 僅上傳者或 Editor+
  - context=edit: 需認證且有編輯權限

### ListMedia 媒體列表

- **端點**: `GET /wp/v2/media`
- **認證**: 可選
- **參數**:
  - 分頁: page, per_page, offset
  - Context: context (view/edit/embed)
  - 篩選: author, author_exclude, media_type, mime_type, status, include, exclude, slug, parent (post)
  - 日期範圍: after, before
  - 搜尋: search
  - 排序: orderby (author/date/id/include/modified/parent/relevance/slug/include_slugs/title), order (asc/desc)
- **前置條件**:
  - 未認證: 僅返回公開可見的媒體
  - 已認證 Author: 可查看自己的所有媒體 + 公開媒體
  - 已認證 Editor+: 可查看所有媒體

## 業務規則

### R1: 角色權限矩陣

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| 上傳媒體 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 查看公開媒體 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 更新自己的媒體 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 更新他人的媒體 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 刪除自己的媒體 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 刪除他人的媒體 | ✗ | ✗ | ✗ | ✓ | ✓ |

### R2: 檔案上傳限制
- 允許的 MIME 類型由 WordPress 設定決定
- 檔案大小上限由伺服器設定決定（upload_max_filesize）
- 圖片會自動生成多種尺寸（thumbnail, medium, large 等）

### R3: 媒體附加到文章
- 透過 post 欄位將媒體附加到文章
- 一個媒體只能附加到一篇文章
- 附加的媒體在文章被刪除時不會自動刪除
- 可將媒體從一篇文章移至另一篇

### R4: Context 回應控制
- view（預設）: 回傳 rendered 欄位，基本資訊
- edit: 回傳所有欄位含 raw 原始值，需認證且有編輯權限
- embed: 精簡回應，含 media_details 和 source_url

### R5: Slug 自動生成
- 從檔案名稱自動產生 slug
- slug 重複時自動加數字後綴
