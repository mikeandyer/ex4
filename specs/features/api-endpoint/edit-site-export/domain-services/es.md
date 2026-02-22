# Event Storming: Edit Site Export Domain Services

> 本 ES 探索的是 Edit Site Export 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/edit-site-export/` 下各 `.feature` 檔案。

---

## Actors

- **EditSiteExportController** [系統]: Edit Site Export REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）委派給對應的 Domain Service 執行。

---

## Aggregates

### SiteExportPackage

> 區塊模板匯出套件。代表一次匯出操作所產生的 ZIP 壓縮檔，包含當前佈景主題的所有區塊模板（templates）、模板組件（template parts）與佈景主題設定檔（theme.json）。此為暫態資源，不持久化於資料庫中。

| 屬性 | 說明 |
|------|------|
| `content_type` | 回應的內容類型，固定為 `application/zip` |
| `content_disposition` | 回應的附件標頭，包含佈景主題名稱作為檔名 |
| `zip_data` | 二進位 ZIP 壓縮資料，包含 templates/、parts/ 目錄及 theme.json |
| `theme_name` | 當前啟用的佈景主題名稱，用於檔名命名 |

---

## Commands

### ExportSiteTemplates

- **Actor**: EditSiteExportController
- **Aggregate**: SiteExportPackage
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 將當前佈景主題的所有區塊模板與模板組件打包為 ZIP 壓縮檔並回傳。ZIP 內包含 templates/ 目錄（所有區塊模板）、parts/ 目錄（所有模板組件）及 theme.json 佈景主題設定檔。回應格式為二進位 ZIP 資料，不遵循標準 JSON 回應格式。
  - Why: 讓管理員能備份或遷移當前佈景主題的區塊模板設計，匯出為可攜帶的 ZIP 檔案。
  - When: EditSiteExportController 收到匯出區塊模板的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - `requester_role` 必須為 Administrator（具備匯出能力）；Subscriber、Contributor、Author、Editor 均不具備匯出權限，拒絕並回傳「not allowed to export templates and template parts」
- 前置（參數）:
  - 無額外參數。此為無參數操作。
- 後置（狀態）:
  - 系統收集所有區塊模板與模板組件，打包為 ZIP 壓縮檔
  - ZIP 檔案包含 templates/ 目錄（區塊模板檔案）與 parts/ 目錄（模板組件檔案）
  - 回應 Content-Type 為 `application/zip`
  - 回應 Content-Disposition 為 `attachment`，檔名包含當前佈景主題名稱
  - 回應本體為二進位 ZIP 資料
  - 此端點不支援分頁（無 total / total_pages 回應標頭）
  - 此端點不支援 context 參數
- 後置（錯誤）:
  - 若 ZIP 生成過程發生內部錯誤，操作失敗並回傳「export generation failed」

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ExportSiteTemplates | `edit-site-export-export.feature` | GET `/wp/v2/edit-site/export` |
