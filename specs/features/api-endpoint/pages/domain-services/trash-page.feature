Feature: TrashPage

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統將頁面 "PAGE-NONEXISTENT" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- 頁面狀態不可為 TRASH

    Example: 已在回收桶的頁面無法再次移至回收桶
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page already trashed"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId 為匿名，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_id 必須為頁面作者且 Author 以上或 Editor 以上

    Example: Author 可將自己的頁面移至回收桶
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

    Example: Author 無法將他人的頁面移至回收桶
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "publish"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可將任何頁面移至回收桶
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 前置（參數）- pageId 為必填

    Example: 未提供 pageId 時操作失敗
      When 系統將頁面移至回收桶，pageId 未提供，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 頁面狀態應變更為 TRASH

    Example: 移至回收桶後狀態為 trash
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的 status 應為 "trash"

  Rule: 後置（狀態）- 原始狀態應被記錄以供日後還原

    Example: 原始狀態被記錄
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統將頁面 "PAGE-001" 移至回收桶，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的 status 應為 "trash"
      And 頁面 "PAGE-001" 的原始狀態應被記錄為 "draft"
