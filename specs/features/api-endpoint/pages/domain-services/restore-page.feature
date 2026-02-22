Feature: RestorePage

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統還原頁面 "PAGE-NONEXISTENT"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- 頁面狀態必須為 TRASH

    Example: 非 trash 狀態的頁面無法還原
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統還原頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page is not in trash"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統還原頁面 "PAGE-001"，requesterId 為匿名，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_id 必須為頁面作者且 Author 以上或 Editor 以上

    Example: Author 可還原自己的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統還原頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

    Example: Author 無法還原他人的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "trash"
      When 系統還原頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可還原任何人的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統還原頁面 "PAGE-001"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 前置（參數）- pageId 為必填

    Example: 未提供 pageId 時操作失敗
      When 系統還原頁面，pageId 未提供，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 頁面狀態應恢復為刪除前記錄的原始狀態

    Example: 還原後頁面恢復為原始狀態
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"，原始狀態為 "draft"
      When 系統還原頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的 status 應為 "draft"

  Rule: 後置（狀態）- 頁面的父頁面階層關係應保持不變

    Example: 還原後父頁面關係不變
      Given 系統中有頁面 "PAGE-PARENT"，作者 "Alice"，title "Parent"，status "publish"
      And 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Child"，parent "PAGE-PARENT"，status "trash"，原始狀態為 "publish"
      When 系統還原頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的 parent 應為 "PAGE-PARENT"
