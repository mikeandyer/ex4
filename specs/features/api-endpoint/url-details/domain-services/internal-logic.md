> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 網址詳細資訊 (URL Details) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-url-details-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [取得網址詳細資訊 (GET)](#21-取得網址詳細資訊-get)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

URL Details 端點需 `edit_posts` capability，即 Contributor 以上角色可存取。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 取得網址詳細資訊 | -- | OK | OK | OK | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_posts` | 取得遠端網址的中繼資料 |

---

## 2. 各操作內部邏輯

### 2.1 取得網址詳細資訊 (GET)

**端點**：`GET /wp/v2/url-details`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_posts` capability（Contributor+），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| url | 必填。不得為空字串。必須通過 `wp_http_validate_url()` 驗證，無效格式回傳錯誤 |

#### 商業邏輯

1. **URL 驗證**：透過 `wp_http_validate_url()` 檢查 URL 格式合法性，拒絕內部 IP、非標準協定等不安全 URL。
2. **快取檢查**：先查詢 site transient 快取（key 為 URL 的 MD5 hash）。
   - 快取命中：直接回傳快取結果。
   - 快取未命中：進行遠端請求。
3. **遠端請求**：透過 `wp_safe_remote_get()` 擷取目標 URL。
   - 請求限制：最大 150KB 回應大小。
   - 自訂 User-Agent（`WP-URLDetails/{wp-version}`）。
   - 若請求失敗（網路錯誤、超時等），回傳錯誤。
4. **HTML 解析**：從回應的 `<head>` 區段解析中繼資料：
   - **title**：透過正則表達式擷取 `<title>` 標籤內容。
   - **icon**：擷取 `<link rel="icon">` 或 `<link rel="shortcut icon">` 的 href。
   - **description**：擷取 `<meta name="description">` 或 `<meta property="og:description">` 的 content。
   - **image**：擷取 `<meta property="og:image">` 的 content。
5. **快取寫入**：將解析結果儲存為 site transient，有效期 **1 小時**。
6. **缺失欄位處理**：若目標網頁缺少某項中繼資料，對應欄位回傳**空字串**。

#### 副作用

| 階段 | 事件 | 說明 |
|------|------|------|
| 快取 | `set_site_transient` | 成功擷取後寫入快取（1 小時 TTL，key 為 MD5 hash） |
| 請求 | `wp_safe_remote_get` | 對外部 URL 發送 HTTP GET 請求 |

---

## 3. 回應格式

### 回應欄位

所有欄位皆為**唯讀** (readonly)。

| 欄位 | 型別 | 說明 |
|------|------|------|
| title | string | 網頁標題（`<title>` 標籤內容） |
| icon | string | 網站圖示 URL（`<link rel="icon">` href） |
| description | string | 網頁描述（`<meta name="description">` 或 `og:description`） |
| image | string | 預覽圖片 URL（`og:image`） |

### 缺失欄位行為

- 所有缺失的欄位回傳**空字串** `""`，而非 `null`。

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | Site transient 快取 | 成功結果快取 1 小時（MD5 key） | 未測試 |
| G-02 | 快取命中行為 | 快取命中時不發送遠端請求，直接回傳快取結果 | 未測試 |
| G-03 | 150KB 回應限制 | `wp_safe_remote_get` 限制最大回應大小為 150KB | 未測試 |
| G-04 | 自訂 User-Agent | 請求時使用 `WP-URLDetails/{wp-version}` 作為 User-Agent | 未測試 |
| G-05 | `wp_http_validate_url` | URL 安全性驗證（拒絕內部 IP、不安全協定） | 已部分覆蓋（有測試無效格式，未測試內部 IP） |
| G-06 | og:description 降級 | 優先使用 `<meta name="description">`，不存在時降級到 `og:description` | 未測試降級行為 |
| G-07 | HTML 解析正則表達式 | 僅解析 `<head>` 區段，使用正則表達式而非 DOM parser | 未測試（依賴 fake adapter） |
| G-08 | shortcut icon 支援 | 除 `rel="icon"` 外也支援 `rel="shortcut icon"` | 未測試 |

### Feature 已涵蓋且與內部邏輯一致

- Contributor 以上可存取（Subscriber 被拒絕）
- url 參數必填（空字串被拒絕）
- 無效 URL 格式被拒絕
- 回應包含 title、icon、description、image 四個欄位
- 缺失的中繼資料對應欄位為空字串
- 遠端網址無法存取時回傳錯誤
- 所有回應欄位為唯讀
