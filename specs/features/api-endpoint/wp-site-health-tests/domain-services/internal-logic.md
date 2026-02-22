> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 網站健康檢查 (Site Health Tests) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-site-health-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [背景更新測試 (background-updates)](#21-背景更新測試-background-updates)
   - 2.2 [迴路請求測試 (loopback-requests)](#22-迴路請求測試-loopback-requests)
   - 2.3 [HTTPS 狀態測試 (https-status)](#23-https-狀態測試-https-status)
   - 2.4 [dotorg 通訊測試 (dotorg-communication)](#24-dotorg-通訊測試-dotorg-communication)
   - 2.5 [授權標頭測試 (authorization-header)](#25-授權標頭測試-authorization-header)
   - 2.6 [頁面快取測試 (page-cache)](#26-頁面快取測試-page-cache)
   - 2.7 [目錄大小 (directory-sizes)](#27-目錄大小-directory-sizes)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Site Health 端點僅限 Administrator 存取，需具備 `view_site_health_checks` capability。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 取得健康檢查測試結果 | -- | -- | -- | -- | OK |
| 取得目錄大小 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `view_site_health_checks` | 所有健康檢查端點的基礎權限 |

---

## 2. 各操作內部邏輯

### 2.1 背景更新測試 (background-updates)

**端點**：`GET /wp/v2/site-health/tests/background-updates`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `view_site_health_checks` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

- 無輸入參數。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_background_updates()` 方法。
2. 檢查項目包括：
   - WordPress 自動更新功能是否啟用。
   - `wp-cron` 是否正常運作。
   - 檔案系統是否可寫入。
   - 版本控制系統是否干預更新。
3. 根據檢查結果回傳對應的 status：`good`、`recommended` 或 `critical`。

#### 副作用

- 載入 admin textdomain 以取得翻譯字串。

---

### 2.2 迴路請求測試 (loopback-requests)

**端點**：`GET /wp/v2/site-health/tests/loopback-requests`

#### 權限檢查

- 同 2.1。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_loopback_requests()` 方法。
2. 向網站自身發送 HTTP 請求（loopback），驗證伺服器是否能夠對自身發起請求。
3. 此測試用於確認 cron 排程、REST API 回呼等功能是否正常。

---

### 2.3 HTTPS 狀態測試 (https-status)

**端點**：`GET /wp/v2/site-health/tests/https-status`

#### 權限檢查

- 同 2.1。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_https_status()` 方法。
2. 檢查網站是否使用 HTTPS。
3. 根據是否支援 HTTPS 及是否已啟用回傳對應 status。

---

### 2.4 dotorg 通訊測試 (dotorg-communication)

**端點**：`GET /wp/v2/site-health/tests/dotorg-communication`

#### 權限檢查

- 同 2.1。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_dotorg_communication()` 方法。
2. 向 `api.wordpress.org` 發送請求，驗證伺服器是否能夠與 WordPress.org 通訊。
3. 此通訊對外掛/佈景主題更新、核心更新檢查至關重要。

---

### 2.5 授權標頭測試 (authorization-header)

**端點**：`GET /wp/v2/site-health/tests/authorization-header`

#### 權限檢查

- 同 2.1。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_authorization_header()` 方法。
2. 檢查 HTTP 授權標頭（Authorization header）是否被伺服器正確傳遞至 PHP。
3. 某些伺服器配置（如 Apache + CGI/FastCGI）可能會過濾掉 Authorization header。

---

### 2.6 頁面快取測試 (page-cache)

**端點**：`GET /wp/v2/site-health/tests/page-cache`

#### 權限檢查

- 同 2.1。

#### 商業邏輯

1. 委派至 `WP_Site_Health::get_test_page_cache()` 方法。
2. 檢查網站是否啟用了頁面快取。
3. 透過檢查回應 headers（如 `X-Cache`、`Age`）來判斷快取狀態。

---

### 2.7 目錄大小 (directory-sizes)

**端點**：`GET /wp/v2/site-health/directory-sizes`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `view_site_health_checks` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

- 無輸入參數。

#### 商業邏輯

1. 計算各主要目錄的磁碟使用量：
   - **wordpress_size**：WordPress 核心檔案大小。
   - **uploads_size**：`wp-content/uploads/` 目錄大小。
   - **themes_size**：`wp-content/themes/` 目錄大小。
   - **plugins_size**：`wp-content/plugins/` 目錄大小。
   - **database_size**：資料庫大小。
   - **total_size**：以上所有項目的加總。
2. 每個目錄項目包含兩個值：
   - `size`：位元組（bytes）數值。
   - `debug`：人類可讀格式（如 `50.00 MB`）。
3. 此端點可能耗時較長（需遍歷檔案系統計算大小）。

#### 副作用

- 載入 admin textdomain 以取得翻譯字串。
- 遍歷檔案系統（可能造成 I/O 負載）。

---

## 3. 回應格式

### 測試端點回應結構

每個健康檢查測試端點回傳相同的結構：

| 欄位 | 型別 | 說明 |
|------|------|------|
| test | string | 測試識別碼（如 `background_updates`、`dotorg_communication`） |
| label | string | 測試標籤（人類可讀的摘要） |
| status | string | 狀態：`good` / `recommended` / `critical` |
| badge | object | 徽章資訊：`{ label: string, color: string }` |
| description | string | 測試結果的詳細描述（HTML） |
| actions | string | 建議操作（HTML，可能為空字串） |

### 目錄大小回應結構

| 欄位 | 型別 | 說明 |
|------|------|------|
| wordpress_size | object | `{ size: number, debug: string }` — WordPress 核心 |
| uploads_size | object | `{ size: number, debug: string }` — 上傳目錄 |
| themes_size | object | `{ size: number, debug: string }` — 佈景主題目錄 |
| plugins_size | object | `{ size: number, debug: string }` — 外掛目錄 |
| database_size | object | `{ size: number, debug: string }` — 資料庫 |
| total_size | object | `{ size: number, debug: string }` — 總計 |

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | loopback-requests 測試 | 向網站自身發送 HTTP 請求驗證迴路 | 未測試 |
| G-02 | https-status 測試 | 檢查 HTTPS 配置狀態 | 未測試 |
| G-03 | authorization-header 測試 | 檢查 Authorization header 傳遞 | 未測試 |
| G-04 | page-cache 測試 | 檢查頁面快取配置 | 未測試 |
| G-05 | admin textdomain 載入 | 測試端點會載入 admin 翻譯檔 | 未測試 |
| G-06 | badge.color 值域 | color 可能為 `blue`、`orange`、`red`、`green` 等 | 已覆蓋 badge 結構，未驗證 color 具體值域 |
| G-07 | actions HTML 內容 | actions 欄位包含建議操作的 HTML 片段 | 已覆蓋欄位存在性，未驗證 HTML 內容 |
| G-08 | 目錄大小計算耗時 | 可能因檔案系統遍歷而耗時較長 | 未測試效能 |
| G-09 | 目錄大小的 size 值 | size 為位元組數值，debug 為人類可讀字串 | 已部分覆蓋（有驗證結構含 size 與 debug，未驗證具體數值格式） |
| G-10 | 資料庫大小計算 | database_size 透過 SQL 查詢計算 | 未測試 |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可存取（Subscriber/Contributor/Author/Editor 皆被拒絕）
- 背景更新測試回傳 test、status、label、description、badge 欄位
- status 支援 good/recommended/critical 三種狀態
- dotorg 通訊測試的完整回應結構
- badge 包含 label 與 color 欄位
- actions 欄位存在性
- 目錄大小回傳 wordpress_size、uploads_size、themes_size、plugins_size、database_size、total_size
- 每個目錄大小項目包含 size 與 debug 欄位
