Feature: CheckDeletePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證刪除媒體權限，mediaId "MEDIA-001"，requesterId 為匿名，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統驗證刪除媒體權限，mediaId "MEDIA-NONEXISTENT"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（狀態）- requesterId 必須為上傳者本人且 Author 以上，或 requesterRole 為 Editor 以上

    Example: 非上傳者的 Author 無法刪除媒體
      Given 系統中有用戶 "Carol"，角色 "AUTHOR"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統驗證刪除媒體權限，mediaId "MEDIA-001"，requesterId "Carol"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除媒體
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統驗證刪除媒體權限，mediaId "MEDIA-001"，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- mediaId 須為有效的媒體 ID

    Example: 無效的 mediaId 操作失敗
      When 系統驗證刪除媒體權限，mediaId "MEDIA-INVALID"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 上傳者本人 Author 驗證刪除權限時操作成功

    Example: 上傳者 Author 驗證刪除權限成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統驗證刪除媒體權限，mediaId "MEDIA-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

  Rule: 後置（狀態）- Editor 驗證刪除他人媒體權限時操作成功

    Example: Editor 驗證刪除他人媒體權限成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統驗證刪除媒體權限，mediaId "MEDIA-001"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
