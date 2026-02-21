Feature: 刪除範本
  作為系統管理員
  我想要刪除不需要的自訂範本
  以便清理網站的範本配置

  # 參考: https://developer.wordpress.org/rest-api/reference/templates/#delete-a-template

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除範本
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 未認證用戶刪除範本 "twentytwentyfive//custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除範本

    Example: Editor 無法刪除範本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Charlie" 刪除範本 "twentytwentyfive//custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除範本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Alice" 刪除範本 "twentytwentyfive//custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除範本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Frank" 刪除範本 "twentytwentyfive//custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 範本必須存在

    Example: 刪除不存在的範本回傳 404
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除範本預設移至回收桶
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"
      Then 操作成功
      And 範本 "twentytwentyfive//custom-page" 的狀態應為 "trash"

    Example: 刪除後回傳範本資訊
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "twentytwentyfive//custom-page"
      And 查詢結果應包含欄位 "slug" 為 "custom-page"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除範本

    Example: 永久刪除範本
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"，force 為 true
      Then 操作成功
      And 系統中應不存在範本 "twentytwentyfive//custom-page"

    Example: 永久刪除回傳被刪除的範本資訊
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "twentytwentyfive//custom-page"
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: 永久刪除後再查詢應回傳 404
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ==========================================================
  # 刪除不影響其他範本
  # ==========================================================

  Rule: 後置（隔離）- 刪除一個範本不影響其他範本

    Example: 刪除一個範本後其他範本不受影響
      Given 系統中有以下範本：
        | id                            | slug        | title       | status  |
        | twentytwentyfive//custom-page | custom-page | Custom Page | publish |
        | twentytwentyfive//index       | index       | Index       | publish |
        | twentytwentyfive//single      | single      | Single      | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//custom-page"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢範本列表
      Then 操作成功
      And 查詢結果應包含 2 個範本
