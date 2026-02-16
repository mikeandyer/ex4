# Event Storming: 安裝 WordPress（系統自動流程 — 子系統）

- **觸發來源**: [InstallWordPress](../es.md) → 父層部署流程的第三步驟
- **基礎設施方案**: 本機 Docker（MacBook），每個 WordPress 網站 = 一個 Docker 容器 + 共享 MySQL 容器中的獨立 database，port 由系統自動分配

## Actors

- **System** [系統]: 自動化安裝流程的執行者，由父層 InstallWordPress 觸發

## Aggregates

### Website
> 被部署的網站實體（定義於[父層 ES](../es.md)），安裝過程中新增以下屬性

| 屬性 | 型別 | 說明 |
|------|------|------|
| dbName | String | 此網站的 MySQL database 名稱（隨機 UUID 生成） |
| dbUser | String | 此網站的 MySQL 帳號（隨機 UUID 生成） |
| dbPassword | String | 此網站的 MySQL 密碼（隨機 UUID 生成） |
| containerId | String | WordPress Docker container ID |
| containerPort | Integer | 自動分配的 port（如 8081） |
| wpStatus | String | WordPress 實例的運行狀態（如 "running"、"stopped"） |

## External Ports

| Port | 說明 |
|------|------|
| 共享 MySQL | 所有 WordPress 網站共用的 MySQL 容器，每個網站建立獨立的 database |
| Docker Engine | 本機 Docker 環境，負責拉取 image 與管理容器 |

## Commands

### CreateDatabase
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無（本子系統的第一步）
- **參數**: websiteId
- **Description**:
  - What: 在共享 MySQL 容器中為此 WordPress 網站建立專屬的 database 與資料庫帳號
  - Why: 每個 WordPress 網站需要獨立的資料庫來儲存網站內容、用戶資料與設定
  - When: 父層 InstallWordPress 被觸發後，作為第一個子步驟自動執行

#### Rules
- 前置（狀態）:
  - 共享 MySQL 容器必須處於運行中且可連線
  - 該網站尚未有已建立的資料庫（避免重複建立）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（狀態）:
  - 共享 MySQL 中成功建立一個新的 database（名稱為隨機 UUID 生成）
  - 建立一個資料庫帳號與密碼（皆為隨機 UUID 生成）
  - Website 寫入 dbName、dbUser、dbPassword

### DeployWordPressContainer
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: CreateDatabase
- **參數**: websiteId
- **Description**:
  - What: 拉取 WordPress 官方 Docker image 並啟動一個容器，配置連接到已建立的資料庫
  - Why: 將 WordPress 應用部署到 Docker 環境中，使其作為網站的核心應用運行
  - When: CreateDatabase 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - CreateDatabase 步驟必須已完成，且 Website 已有 dbName、dbUser、dbPassword
  - 共享 MySQL 容器必須可連線（WordPress 啟動時需連接 DB）
  - Docker engine 必須處於運行中狀態
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（狀態）:
  - WordPress Docker 容器已啟動且運行中
  - Website 寫入 containerId（Docker container ID）
  - Website 寫入 containerPort（自動分配的 port）

### VerifyInstallation
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: DeployWordPressContainer
- **參數**: websiteId
- **Description**:
  - What: 檢查 WordPress 容器是否正常運行，確認可以透過分配的 port 存取 WordPress
  - Why: 確保安裝成功且可正常運作，才能進入父層後續的 ConfigureWordPress 步驟
  - When: DeployWordPressContainer 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - DeployWordPressContainer 步驟必須已完成
  - Website 必須已有 containerId 與 containerPort
- 前置（外部）:
  - WordPress 容器必須正在運行中（docker_port.is_container_running(containerId)）
  - 容器 HTTP 健康檢查必須通過（docker_port.check_http(containerPort)）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（狀態）:
  - Website 寫入 wpStatus = "running"
  - 父層 InstallWordPress 統一處理 currentStep 與 progressPercentage 的更新

## Read Models

(無)
