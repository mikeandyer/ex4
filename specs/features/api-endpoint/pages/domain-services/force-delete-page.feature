Feature: ForceDeletePage

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統永久刪除頁面 "PAGE-NONEXISTENT"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統永久刪除頁面 "PAGE-001"，requesterId 為匿名，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_id 必須為頁面作者且 Author 以上或 Editor 以上

    Example: Author 可永久刪除自己的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

    Example: Author 無法永久刪除他人的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "trash"
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- pageId 為必填

    Example: 未提供 pageId 時操作失敗
      When 系統永久刪除頁面，pageId 未提供，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 頁面應從資料庫中永久移除

    Example: 永久刪除後頁面不存在
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "trash"
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 以 "PAGE-001" 查詢頁面應為資源不存在

  Rule: 後置（狀態）- 頁面的所有中繼資料應一併移除

    Example: 永久刪除後中繼資料一併移除
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"，含中繼資料
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的中繼資料應一併移除

  Rule: 後置（狀態）- 頁面的所有附屬評論應一併移除

    Example: 永久刪除後評論一併移除
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      And 頁面 "PAGE-001" 有 3 筆評論
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-001" 的評論應一併移除

  Rule: 後置（狀態）- 子頁面的 parent 應被設為 0

    Example: 刪除父頁面後子頁面提升為頂層
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Parent"，status "trash"
      And 系統中有頁面 "PAGE-002"，作者 "Alice"，title "Child"，parent "PAGE-001"
      When 系統永久刪除頁面 "PAGE-001"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 頁面 "PAGE-002" 的 parent 應為 0
