Feature: ResolveMediaAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統查詢媒體 "MEDIA-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- mediaId 須為有效值

    Example: 無效的 mediaId 操作失敗
      When 系統查詢媒體 "MEDIA-INVALID" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- status 為 inherit 時任何人皆可存取

    Example: 公開媒體任何人可存取
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統查詢媒體 "MEDIA-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 trash 時僅上傳者本人或 Editor 以上可存取

    Example: 回收桶中的媒體上傳者可存取
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "trash"
      When 系統查詢媒體 "MEDIA-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 回收桶中的媒體 Editor 可存取
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "trash"
      When 系統查詢媒體 "MEDIA-001" 的存取權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 trash 時其他 Author 或未認證用戶視為不存在

    Example: 回收桶中的媒體其他 Author 不可存取
      Given 系統中有用戶 "Carol"，角色 "AUTHOR"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "trash"
      When 系統查詢媒體 "MEDIA-001" 的存取權限，requesterId "Carol"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

    Example: 回收桶中的媒體未認證用戶不可存取
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "trash"
      When 系統查詢媒體 "MEDIA-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "media not found"
