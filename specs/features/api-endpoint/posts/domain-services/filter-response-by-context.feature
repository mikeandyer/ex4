Feature: FilterResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統以 "invalid" context 過濾文章 "POST-001" 的回應欄位
      Then 操作失敗

  Rule: 前置（參數）- edit context 需要 requesterId 為文章作者且 requesterRole 為 Author 以上

    Example: 未認證用戶使用 edit context 應失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統以 "edit" context 過濾文章 "POST-001" 的回應欄位，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位，不包含 raw、password、generated_slug、permalink_template

    Example: view context 包含 content.rendered
      Given 系統中有文章 "POST-001"，作者 "Alice"，含 content
      When 系統以 "view" context 過濾文章 "POST-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "content.rendered"
      And 查詢結果不應包含欄位 "content.raw"
      And 查詢結果不應包含欄位 "password"
      And 查詢結果不應包含欄位 "generated_slug"
      And 查詢結果不應包含欄位 "permalink_template"

  Rule: 後置（狀態）- view context 包含 date_gmt、modified_gmt、class_list 欄位

    Example: view context 包含必要欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統以 "view" context 過濾文章 "POST-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "class_list"

  Rule: 後置（狀態）- edit context 回傳所有欄位

    Example: edit context 包含 raw、password、generated_slug、permalink_template
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統以 "edit" context 過濾文章 "POST-001" 的回應欄位，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含欄位 "content.raw"
      And 查詢結果應包含欄位 "password"
      And 查詢結果應包含欄位 "generated_slug"
      And 查詢結果應包含欄位 "permalink_template"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅包含精簡欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統以 "embed" context 過濾文章 "POST-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "excerpt"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "featured_media"
      And 查詢結果不應包含欄位 "content"
      And 查詢結果不應包含欄位 "comment_status"
      And 查詢結果不應包含欄位 "meta"
