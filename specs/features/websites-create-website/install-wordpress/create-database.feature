Feature: CreateDatabase
  作為系統
  基礎設施方案：本機 Docker（MacBook）+ 共享 MySQL 容器
  在安裝 WordPress 的子流程中
  需要在共享 MySQL 容器中為此網站建立專屬的 database 與帳號

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 共享 MySQL 容器必須處於運行中且可連線

    Example: MySQL 不可連線時無法建立資料庫
      Given 共享 MySQL 狀態為 "unavailable"
      When 系統對網站 "WEB-001" 建立資料庫
      Then 操作失敗

  Rule: 前置（狀態）- 該網站尚未有已建立的資料庫

    Example: 網站已有資料庫時無法重複建立
      Given 網站 "WEB-001" 的資料庫資訊為：
        | dbName      | dbUser       | dbPassword   |
        | wp_db_001   | wp_user_001  | wp_pass_001  |
      When 系統對網站 "WEB-001" 建立資料庫
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 建立資料庫
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Website 應寫入 dbName

    Example: 建立資料庫成功後網站應記錄 dbName
      When 系統對網站 "WEB-001" 建立資料庫
      Then 操作成功
      And 網站 "WEB-001" 的 dbName 應為非空值

  Rule: 後置（狀態）- Website 應寫入 dbUser

    Example: 建立資料庫成功後網站應記錄 dbUser
      When 系統對網站 "WEB-001" 建立資料庫
      Then 操作成功
      And 網站 "WEB-001" 的 dbUser 應為非空值

  Rule: 後置（狀態）- Website 應寫入 dbPassword

    Example: 建立資料庫成功後網站應記錄 dbPassword
      When 系統對網站 "WEB-001" 建立資料庫
      Then 操作成功
      And 網站 "WEB-001" 的 dbPassword 應為非空值
