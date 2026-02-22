Feature: ResolveStatusAccessPermission

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的文章狀態必須為已註冊的非內部狀態

    Example: 內部狀態 auto-draft 不可存取
      When 系統驗證文章狀態存取權限，requesterId "Bob"，requesterRole "EDITOR"，statusSlug "auto-draft"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "status not found"

    Example: 不存在的狀態不可存取
      When 系統驗證文章狀態存取權限，requesterId "Bob"，requesterRole "EDITOR"，statusSlug "nonexistent"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "status not found"

  Rule: 前置（狀態）- 非公開狀態需已認證用戶且具備編輯文章的能力

    Example: 未認證用戶存取非公開狀態 draft 操作失敗
      When 系統驗證文章狀態存取權限，requesterId 為匿名，requesterRole 為匿名，statusSlug "draft"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 存取非公開狀態 draft 操作失敗
      When 系統驗證文章狀態存取權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，statusSlug "draft"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- statusSlug 不得為空

    Example: statusSlug 為空時操作失敗
      When 系統驗證文章狀態存取權限，requesterId "Bob"，requesterRole "EDITOR"，statusSlug 為空，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "status not found"

  Rule: 前置（參數）- context 為 edit 時用戶必須已認證且具備編輯文章的能力

    Example: 未認證用戶使用 edit context 存取 publish 操作失敗
      When 系統驗證文章狀態存取權限，requesterId 為匿名，requesterRole 為匿名，statusSlug "publish"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 公開狀態任何人皆可存取

    Example: 未認證用戶存取 publish 成功
      When 系統驗證文章狀態存取權限，requesterId 為匿名，requesterRole 為匿名，statusSlug "publish"，context "view"
      Then 操作成功

  Rule: 後置（狀態）- 具備編輯文章能力的已認證用戶可存取非公開狀態

    Example: Contributor 存取 draft 成功
      When 系統驗證文章狀態存取權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，statusSlug "draft"，context "view"
      Then 操作成功

    Example: Editor 存取 private 成功
      When 系統驗證文章狀態存取權限，requesterId "Bob"，requesterRole "EDITOR"，statusSlug "private"，context "view"
      Then 操作成功
