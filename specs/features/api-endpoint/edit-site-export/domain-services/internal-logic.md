> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊模板匯出 (Edit Site Export) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-edit-site-export-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [匯出 (EXPORT)](#21-匯出-export)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Edit Site Export 端點僅限 Administrator 存取，需具備 `export` capability。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 匯出區塊模板 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `export` | 匯出區塊模板與模板組件 |

---

## 2. 各操作內部邏輯

### 2.1 匯出 (EXPORT)

**端點**：`GET /wp/v2/edit-site/export`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `export` capability（僅 Administrator），否則回傳 403。
   - 錯誤訊息為 `not allowed to export templates and template parts`。

#### 輸入驗證

- 無輸入參數。此為單一 GET 端點。

#### 商業邏輯

1. 呼叫 `wp_generate_block_templates_export_file()` 生成 ZIP 檔案。
2. ZIP 檔案包含：
   - **templates/** 目錄：所有區塊模板（如 index.html、single.html）。
   - **parts/** 目錄：所有模板組件（如 header.html、footer.html）。
   - **theme.json**：佈景主題設定檔。
3. ZIP 生成過程：
   - 先建立暫存檔案。
   - 將模板與模板組件寫入 ZIP。
   - 設定回應 headers（Content-Type、Content-Disposition）。
   - 串流 ZIP 內容至客戶端。
   - **刪除暫存檔案**。
   - 呼叫 `exit` 終止 PHP 進程（不會經過正常的 REST API 回應流程）。
4. Content-Disposition header 包含佈景主題名稱作為檔名。

#### 副作用

| 階段 | 事件 | 說明 |
|------|------|------|
| 生成 | 暫存檔案建立 | 在伺服器暫存目錄建立 ZIP 檔案 |
| 串流後 | 暫存檔案刪除 | 串流完成後自動清理暫存檔案 |
| 串流後 | `exit` | PHP 進程終止，不經過正常 REST 回應流程 |

---

## 3. 回應格式

### 此端點不遵循標準 REST API 回應格式

- **Content-Type**：`application/zip`
- **Content-Disposition**：`attachment; filename={theme-name}.zip`
- **回應本體**：二進位 ZIP 資料
- **無分頁**：無 `X-WP-Total` / `X-WP-TotalPages` headers
- **無 context 參數**：不支援 view/edit/embed context

### ZIP 內部結構

```
{theme-name}/
  templates/
    index.html
    single.html
    archive.html
    ...
  parts/
    header.html
    footer.html
    ...
  theme.json
```

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | PHP exit 行為 | 串流完成後呼叫 `exit` 終止進程 | 未測試（fake adapter 不會實際終止進程） |
| G-02 | 暫存檔案清理 | 串流後自動刪除暫存 ZIP 檔案 | 未測試 |
| G-03 | theme.json 包含 | ZIP 中包含佈景主題的 theme.json | 未測試 |
| G-04 | ZIP 內部目錄結構 | templates/ 與 parts/ 目錄結構 | 已部分覆蓋（有驗證包含模板目錄與模板組件目錄） |
| G-05 | 大型匯出效能 | 大量模板時的記憶體與效能表現 | 未測試 |
| G-06 | `wp_generate_block_templates_export_file` 失敗 | 生成 ZIP 失敗時的錯誤處理 | 已覆蓋（有測試伺服器錯誤情境） |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可匯出（Subscriber/Contributor/Author/Editor 皆被拒絕）
- 回應 Content-Type 為 `application/zip`
- Content-Disposition 包含佈景主題名稱
- 回應內容為有效的 ZIP 檔案
- ZIP 包含模板與模板組件
- 匯出生成失敗時回傳錯誤
- 不支援分頁與 context 參數
