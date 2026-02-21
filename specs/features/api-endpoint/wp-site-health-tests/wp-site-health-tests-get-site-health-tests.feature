Feature: 取得網站健康檢查測試結果
  作為系統管理員
  我想要取得網站健康檢查的測試結果
  以便了解網站的背景更新與通訊狀態是否正常

  # 參考: https://developer.wordpress.org/rest-api/reference/wp-site-health-tests/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 view_site_health_checks 能力（Administrator）

    Example: 未認證用戶無法取得背景更新測試結果
      When 未認證用戶取得背景更新測試結果
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得背景更新測試結果
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 取得背景更新測試結果
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得背景更新測試結果
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 取得背景更新測試結果
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得背景更新測試結果
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 取得背景更新測試結果
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得背景更新測試結果
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 取得背景更新測試結果
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 背景更新測試
  # ==========================================================

  Rule: 後置（背景更新）- 可取得背景更新測試結果

    Example: Administrator 取得背景更新測試結果（狀態良好）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的背景更新測試狀態為 "good"
      When 用戶 "Admin" 取得背景更新測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "test" 為 "background_updates"
      And 查詢結果應包含欄位 "status" 為 "good"
      And 查詢結果應包含欄位 "label" 不為空
      And 查詢結果應包含欄位 "description" 不為空
      And 查詢結果應包含欄位 "badge"

    Example: Administrator 取得背景更新測試結果（需要關注）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的背景更新測試狀態為 "recommended"
      When 用戶 "Admin" 取得背景更新測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "test" 為 "background_updates"
      And 查詢結果應包含欄位 "status" 為 "recommended"

    Example: Administrator 取得背景更新測試結果（嚴重問題）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的背景更新測試狀態為 "critical"
      When 用戶 "Admin" 取得背景更新測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "test" 為 "background_updates"
      And 查詢結果應包含欄位 "status" 為 "critical"

  # ==========================================================
  # dotorg 通訊測試
  # ==========================================================

  Rule: 後置（dotorg 通訊）- 可取得 dotorg 通訊測試結果

    Example: Administrator 取得 dotorg 通訊測試結果（狀態良好）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的 dotorg 通訊測試狀態為 "good"
      When 用戶 "Admin" 取得 dotorg 通訊測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "test" 為 "dotorg_communication"
      And 查詢結果應包含欄位 "status" 為 "good"
      And 查詢結果應包含欄位 "label" 不為空
      And 查詢結果應包含欄位 "description" 不為空

    Example: Administrator 取得 dotorg 通訊測試結果（嚴重問題）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的 dotorg 通訊測試狀態為 "critical"
      When 用戶 "Admin" 取得 dotorg 通訊測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "test" 為 "dotorg_communication"
      And 查詢結果應包含欄位 "status" 為 "critical"

  # ==========================================================
  # 回應欄位完整性
  # ==========================================================

  Rule: 後置（欄位）- 測試結果包含完整的欄位

    Example: 背景更新測試結果包含 badge 資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的背景更新測試狀態為 "good"
      When 用戶 "Admin" 取得背景更新測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "badge"
      And 查詢結果的 badge 應包含 "label" 欄位
      And 查詢結果的 badge 應包含 "color" 欄位

    Example: 測試結果包含 actions 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的背景更新測試狀態為 "recommended"
      When 用戶 "Admin" 取得背景更新測試結果
      Then 操作成功
      And 查詢結果應包含欄位 "actions"

  # ==========================================================
  # 未認證用戶無法取得 dotorg 測試
  # ==========================================================

  Rule: 前置（dotorg 認證）- dotorg 測試同樣需要 Administrator 權限

    Example: 未認證用戶無法取得 dotorg 通訊測試結果
      When 未認證用戶取得 dotorg 通訊測試結果
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 無法取得 dotorg 通訊測試結果
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 取得 dotorg 通訊測試結果
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"
