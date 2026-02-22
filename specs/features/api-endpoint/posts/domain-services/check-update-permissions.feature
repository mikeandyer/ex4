Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |
      | Dave   | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 未認證用戶無法更新文章
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 請求者必須為文章作者且 Author 以上，或 Editor 以上

    Example: 非作者且非 Editor 無法更新文章
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requestedStatus 為 publish 時 requesterRole 必須為 Author 以上

    Example: Contributor 無法將 status 改為 publish
      Given 系統中有文章 "POST-001"，作者 "Dave"，status "draft"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，requestedStatus "publish"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requestedAuthorId 不等於 requesterId 時 requesterRole 必須為 Editor 以上

    Example: Author 無法指定他人為作者
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 用戶 "Bob" 的 ID 為 "USER-BOB"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Alice"，requesterRole "AUTHOR"，requestedAuthorId "USER-BOB"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requestedSticky 有指定時 requesterRole 必須為 Editor 以上

    Example: Author 無法變更 sticky
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Alice"，requesterRole "AUTHOR"，requestedSticky true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 作者具備更新權限時操作成功

    Example: 作者驗證更新權限成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

  Rule: 後置（狀態）- Editor 具備更新權限時操作成功

    Example: Editor 驗證更新權限成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
