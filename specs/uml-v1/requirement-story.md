# 部署網站

## 概述

當用戶建立網站後，系統自動將 WordPress 網站部署至基礎設施上，經過配置基礎設施、安裝 WordPress、設定 WordPress、配置 DNS 四個步驟，使網站正式上線運作。

- **What**: 系統自動將 WordPress 網站部署至基礎設施上，經過配置基礎設施、安裝 WordPress、設定 WordPress、配置 DNS 四個步驟，使網站正式上線運作。
- **Why**: 用戶建立網站後，需要一個自動化的部署流程來完成所有基礎設施配置與軟體安裝，讓用戶無需手動操作即可獲得一個可運作的 WordPress 網站。
- **When**: 當 WebsiteCreated 事件被觸發後，系統自動啟動此流程。

---

## 觸發條件

- **觸發類型**: 事件驅動
- **觸發來源**: WebsiteCreated 領域事件
- **前提條件**: 該網站不可已有進行中的部署，且網站不可已上線（即網站狀態不為 DEPLOYING 或 ACTIVE）

---

## 參與者

- **Website**: 被部署的網站實體，狀態會在部署過程中變遷
- **Deployment**: 部署紀錄，記錄部署的步驟進度、時間戳記
- **DeploymentLog**: 部署日誌，記錄每個步驟的執行結果
- **User**: 用戶，可在部署失敗時發起重試

---

## 狀態變遷

Website 的狀態流轉：

### 首次部署

`PROVISIONING` → `DEPLOYING` → `ACTIVE`（成功）/ `FAILED`（失敗）

### 重試部署

`FAILED` → `DEPLOYING` → `ACTIVE`（成功）/ `FAILED`（失敗）

---

## 流程步驟

前一個步驟必須完成後，才能執行下一個步驟。

### 步驟一：PROVISION_INFRASTRUCTURE

- **描述**: 配置基礎設施資源（命名空間、運算資源、儲存空間）
- **前置步驟**: 無
- **失敗情境**: 基礎設施資源不足（運算資源或儲存空間配額已滿）、基礎設施服務不可用（雲端服務暫時無法連線）

### 步驟二：INSTALL_WORDPRESS

- **描述**: 下載並安裝 WordPress 至基礎設施上
- **前置步驟**: 步驟一
- **失敗情境**: WordPress 套件下載失敗（網路問題或來源不可用）、安裝過程中基礎設施異常（磁碟寫入錯誤、權限不足）

### 步驟三：CONFIGURE_WORDPRESS

- **描述**: 設定 WordPress 管理員帳號、網站名稱、產業主題
- **前置步驟**: 步驟二
- **失敗情境**: WordPress 服務未就緒（安裝後實例未正確啟動）、資料庫連線失敗（資料庫不可達或連線逾時）、管理員帳號建立失敗（內部衝突）、產業主題設定失敗（主題不可用或套用失敗）、設定指令逾時

### 步驟四：CONFIGURE_DNS

- **描述**: 將子網域對應至部署完成的 WordPress 網站
- **前置步驟**: 步驟三
- **失敗情境**: DNS 服務不可用（DNS 提供商 API 無法連線）、子網域衝突（該子網域已被其他記錄佔用）、DNS 記錄建立逾時（API 回應超時）、DNS 驗證失敗（建立記錄後驗證解析結果不正確）

---

## 成功結果

- **最終狀態**: Website 狀態變為 ACTIVE，部署進度百分比設為 100，記錄 deploymentCompletedAt
- **產出資料**: wordpressUrl（WordPress 網站 URL）、wpAdminUrl（管理後台 URL）、wpAdminUser（管理員帳號）、wpAdminPassword（管理員密碼）
- **觸發事件**: DeploymentCompleted（攜帶 websiteId、wordpressUrl、wpAdminUrl、wpAdminUser、wpAdminPassword、deploymentCompletedAt）

---

## 失敗與復原

### 失敗情境

- 任一部署步驟（PROVISION_INFRASTRUCTURE、INSTALL_WORDPRESS、CONFIGURE_WORDPRESS、CONFIGURE_DNS）執行失敗時，整個部署視為失敗

### 失敗後狀態

- Website 狀態從 DEPLOYING 轉變為 FAILED
- 記錄 errorMessage（錯誤訊息）
- 失敗的步驟寫入一筆狀態為 failed 的 DeploymentLog

### 復原方式

- 用戶手動重試：用戶對部署失敗的網站發起重試，系統重新從第一個步驟開始執行整個部署流程

---

## 用戶互動

### 重試部署

- **前提條件**:
  - 用戶必須已認證
  - 用戶必須擁有該網站
  - 網站狀態必須為 FAILED
- **操作效果**: 網站狀態從 FAILED 轉變為 DEPLOYING，errorMessage 被清除，部署進度百分比重設為 0，deploymentStartedAt 更新為重試時間。系統重新從第一個步驟（PROVISION_INFRASTRUCTURE）開始執行整個部署流程。觸發 DeploymentRetried 事件（攜帶 websiteId、retriedAt）。

---

## 副作用

### 領域事件

- **DeploymentStarted**: websiteId, deploymentStartedAt — 部署流程啟動時觸發（狀態從 PROVISIONING → DEPLOYING）
- **DeploymentCompleted**: websiteId, wordpressUrl, wpAdminUrl, wpAdminUser, wpAdminPassword, deploymentCompletedAt — 所有四個步驟皆完成後觸發
- **DeploymentFailed**: websiteId, failedStep, errorMessage, failedAt — 任一步驟失敗時觸發
- **DeploymentRetried**: websiteId, retriedAt — 用戶重試部署時觸發（狀態從 FAILED → DEPLOYING）

### 日誌紀錄

- **格式**: DeploymentLog，包含 stepName（步驟名稱）、status（running / completed / failed）、message（訊息）、timestamp（時間戳記）
- **寫入時機**: 每個步驟開始執行（status: running）、完成（status: completed）或失敗（status: failed）時，各寫入一筆
