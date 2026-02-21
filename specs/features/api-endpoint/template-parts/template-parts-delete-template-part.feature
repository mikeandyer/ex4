Feature: 刪除模板組件
  作為系統管理員
  我想要刪除模板組件
  以便移除不再需要的自訂 header、footer 或 sidebar 區域

  # 參考: https://developer.wordpress.org/rest-api/reference/template-parts/#delete-a-template-part

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除模板組件
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 未認證用戶刪除模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除模板組件

    Example: Subscriber 無法刪除模板組件
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Frank" 刪除模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除模板組件
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Charlie" 刪除模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除模板組件
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Alice" 刪除模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除模板組件
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Dave" 刪除模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 模板組件必須存在

    Example: 刪除不存在的模板組件回傳 404
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//nonexist"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除模板組件預設移至回收桶
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header"
      Then 操作成功
      And 模板組件 "flavor-developer//header" 的狀態應為 "TRASH"

    Example: 刪除後回傳模板組件資訊
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除模板組件
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status |
        | flavor-developer//header | header | flavor-developer | header | TRASH  |
      When 用戶 "Admin" 永久刪除模板組件 "flavor-developer//header"
      Then 操作成功
      And 系統中應不存在模板組件 "flavor-developer//header"

    Example: 可永久刪除非 trash 狀態的模板組件
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 永久刪除模板組件 "flavor-developer//header"
      Then 操作成功
      And 系統中應不存在模板組件 "flavor-developer//header"

    Example: 永久刪除不存在的模板組件回傳 404
      When 用戶 "Admin" 永久刪除模板組件 "flavor-developer//nonexist"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"
