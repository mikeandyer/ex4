Feature: RestorePost

  Background:
    Given 系統中有以下用戶：
      | name   | role        |
      | Alice  | AUTHOR      |
      | Bob    | EDITOR      |
      | Dave   | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統還原文章 "POST-NONEXISTENT"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（狀態）- 文章狀態必須為 TRASH

    Example: 非回收桶文章還原應失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "draft"
      When 系統還原文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post is not in trash"

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 未認證用戶無法還原
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統還原文章 "POST-001"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 請求者必須為文章作者且 Author 以上，或 Editor 以上

    Example: 非作者且非 Editor 無法還原
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統還原文章 "POST-001"，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 文章狀態應恢復為刪除前記錄的原始狀態

    Example: 還原成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"，previousStatus "draft"
      When 系統還原文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 status 應為 "draft"

  Rule: 後置（狀態）- 文章的分類與標籤關聯應保持不變

    Example: 還原後 categories、tags 保持不變
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"，categories ["CAT-01"]
      When 系統還原文章 "POST-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 categories 應包含 "CAT-01"
