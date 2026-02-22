Feature: ResolvePostTypeAccessPermission

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的文章類型必須為已註冊且 show_in_rest 為 true

    Example: 不存在的文章類型不可存取
      When 系統驗證文章類型存取權限，requesterId "Bob"，requesterRole "EDITOR"，typeSlug "nonexistent"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "type not found"

    Example: show_in_rest 為 false 的文章類型不可存取
      When 系統驗證文章類型存取權限，requesterId "Bob"，requesterRole "EDITOR"，typeSlug "revision"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "type not found"

  Rule: 前置（參數）- typeSlug 不得為空

    Example: typeSlug 為空時操作失敗
      When 系統驗證文章類型存取權限，requesterId "Bob"，requesterRole "EDITOR"，typeSlug 為空，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "type not found"

  Rule: 前置（參數）- context 為 edit 時 requesterId 必須為已認證用戶

    Example: 未認證用戶使用 edit context 操作失敗
      When 系統驗證文章類型存取權限，requesterId 為匿名，requesterRole 為匿名，typeSlug "post"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requesterRole 必須為 Contributor 以上

    Example: Subscriber 使用 edit context 操作失敗
      When 系統驗證文章類型存取權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，typeSlug "post"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view 與 embed context 下任何人皆可存取已註冊文章類型

    Example: 未認證用戶以 view context 存取 post 成功
      When 系統驗證文章類型存取權限，requesterId 為匿名，requesterRole 為匿名，typeSlug "post"，context "view"
      Then 操作成功

    Example: 未認證用戶以 embed context 存取 page 成功
      When 系統驗證文章類型存取權限，requesterId 為匿名，requesterRole 為匿名，typeSlug "page"，context "embed"
      Then 操作成功

  Rule: 後置（狀態）- Contributor 以上可使用 edit context

    Example: Contributor 以 edit context 存取 post 成功
      When 系統驗證文章類型存取權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，typeSlug "post"，context "edit"
      Then 操作成功
