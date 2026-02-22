Feature: ResolveTaxonomyAccess

  Background:
    Given 系統中有以下用戶：
      | name    | role       |
      | Alice   | AUTHOR     |
      | Bob     | EDITOR     |
      | Charlie | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的分類法必須為已註冊且公開的分類法

    Example: 分類法不存在時操作失敗
      When 系統查詢分類法 "nonexistent" 的存取權限，requester_id "Bob"，requester_role "EDITOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "taxonomy not found"

    Example: 非公開分類法操作失敗
      Given 系統中有已註冊分類法 "nav_menu"，show_in_rest false
      When 系統查詢分類法 "nav_menu" 的存取權限，requester_id "Bob"，requester_role "EDITOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "taxonomy not found"

  Rule: 前置（參數）- taxonomy_slug 為必填不得為空字串

    Example: taxonomy_slug 為空字串時操作失敗
      When 系統查詢分類法 "" 的存取權限，requester_id "Bob"，requester_role "EDITOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "taxonomy not found"

  Rule: 前置（參數）- context 為 edit 時 requester_id 必須為已認證用戶

    Example: edit context 匿名用戶操作失敗
      Given 系統中有已註冊公開分類法 "category"
      When 系統查詢分類法 "category" 的存取權限，requester_id 為匿名，requester_role 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requester_role 必須為 Editor 以上

    Example: edit context Author 操作失敗
      Given 系統中有已註冊公開分類法 "category"
      When 系統查詢分類法 "category" 的存取權限，requester_id "Alice"，requester_role "AUTHOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view 與 embed context 為公開任何人皆可存取

    Example: 匿名用戶以 view context 存取分類法
      Given 系統中有已註冊公開分類法 "category"
      When 系統查詢分類法 "category" 的存取權限，requester_id 為匿名，requester_role 為匿名，context "view"
      Then 操作成功

    Example: 匿名用戶以 embed context 存取分類法
      Given 系統中有已註冊公開分類法 "post_tag"
      When 系統查詢分類法 "post_tag" 的存取權限，requester_id 為匿名，requester_role 為匿名，context "embed"
      Then 操作成功

  Rule: 後置（狀態）- edit context 需要 Editor 以上角色

    Example: Editor 以 edit context 存取分類法成功
      Given 系統中有已註冊公開分類法 "category"
      When 系統查詢分類法 "category" 的存取權限，requester_id "Bob"，requester_role "EDITOR"，context "edit"
      Then 操作成功
