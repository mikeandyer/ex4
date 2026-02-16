Feature: HandleDeploymentFailure
  作為系統
  當任何部署步驟執行失敗時
  需要記錄錯誤並將網站標記為部署失敗

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING

    Example: 網站狀態為 ACTIVE 時無法處理部署失敗
      Given 系統中有以下網站：
        | websiteId | name     | status | subdomain    |
        | WEB-002   | Old Site | ACTIVE | old-site-456 |
      When 系統對網站 "WEB-002" 處理部署失敗，步驟 "PROVISION_INFRASTRUCTURE"，原因 "Connection timeout"
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 處理部署失敗，步驟 "PROVISION_INFRASTRUCTURE"，原因 "Connection timeout"
      Then 操作失敗

  Rule: 前置（參數）- failedStep 必須為有效的部署步驟名稱

    Example: 無效的步驟名稱時操作失敗
      When 系統對網站 "WEB-001" 處理部署失敗，步驟 "INVALID_STEP"，原因 "Some error"
      Then 操作失敗

  Rule: 前置（參數）- errorMessage 必須非空

    Example: 錯誤訊息為空時操作失敗
      When 系統對網站 "WEB-001" 處理部署失敗，步驟 "PROVISION_INFRASTRUCTURE"，原因 ""
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- Website 狀態應從 DEPLOYING 變為 FAILED

    Example: 處理部署失敗後網站狀態與錯誤資訊更新
      When 系統對網站 "WEB-001" 處理部署失敗，步驟 "PROVISION_INFRASTRUCTURE"，原因 "Connection timeout"
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field        | value                    |
        | status       | FAILED                   |
        | currentStep  | PROVISION_INFRASTRUCTURE |
        | errorMessage | Connection timeout       |

  Rule: 後置（狀態）- 應記錄一筆部署日誌

    Example: 處理部署失敗後記錄失敗日誌
      When 系統對網站 "WEB-001" 處理部署失敗，步驟 "PROVISION_INFRASTRUCTURE"，原因 "Connection timeout"
      Then 操作成功
      When 查詢網站 "WEB-001" 的部署日誌
      Then 日誌應包含：
        | step                     | status | message            |
        | PROVISION_INFRASTRUCTURE | failed | Connection timeout |
