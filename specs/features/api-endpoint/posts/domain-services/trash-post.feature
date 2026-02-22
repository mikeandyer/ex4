Feature: TrashPost

  Background:
    Given 系統中有以下用戶：
      | name   | role        |
      | Alice  | AUTHOR      |
      | Bob    | EDITOR      |
      | Dave   | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統對文章 "POST-NONEXISTENT" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（狀態）- 文章狀態不可為 TRASH

    Example: 已回收文章再次移至回收桶應失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "trash"
      When 系統對文章 "POST-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post already trashed"

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 未認證用戶無法移至回收桶
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "draft"
      When 系統對文章 "POST-001" 移至回收桶，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 請求者必須為文章作者且 Author 以上，或 Editor 以上

    Example: 非作者且非 Editor 無法移至回收桶
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "draft"
      When 系統對文章 "POST-001" 移至回收桶，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 文章狀態應變更為 TRASH

    Example: 移至回收桶成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "draft"
      When 系統對文章 "POST-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 status 應為 "trash"

  Rule: 後置（狀態）- 原始狀態應被記錄以供日後還原

    Example: 原始狀態應被記錄
      Given 系統中有文章 "POST-001"，作者 "Alice"，status "draft"
      When 系統對文章 "POST-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 文章 "POST-001" 的 previousStatus 應已設定
