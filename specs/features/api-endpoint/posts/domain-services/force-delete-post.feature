Feature: ForceDeletePost

  Background:
    Given 系統中有以下用戶：
      | name   | role        |
      | Alice  | AUTHOR      |
      | Bob    | EDITOR      |
      | Dave   | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統永久刪除文章 "POST-NONEXISTENT"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 未認證用戶無法永久刪除
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統永久刪除文章 "POST-001"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 請求者必須為文章作者且 Author 以上，或 Editor 以上

    Example: 非作者且非 Editor 無法永久刪除
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統永久刪除文章 "POST-001"，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 文章應從資料庫中永久移除

    Example: 永久刪除成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統永久刪除文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 應不存在於資料庫

  Rule: 後置（狀態）- 文章的所有中繼資料應一併移除

    Example: 刪除時 meta 一併移除
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"，meta {"key": "value"}
      When 系統永久刪除文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 meta 應已移除

  Rule: 後置（狀態）- 文章的所有分類法關聯應一併移除

    Example: 刪除時 categories、tags 一併移除
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"，categories ["CAT-01"]
      When 系統永久刪除文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 categories 關聯應已移除
