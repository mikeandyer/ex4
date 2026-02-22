Feature: FilterPageResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "invalid"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  Rule: 前置（參數）- edit context 需要 requester_id 為頁面作者且 Author 以上或 Editor 以上

    Example: 非作者的 Author 使用 edit context 操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "edit"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 匿名用戶使用 edit context 操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "edit"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位不含 raw

    Example: view context 回傳完整 rendered 欄位
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "view"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 date
      And 查詢結果應包含 date_gmt
      And 查詢結果應包含 modified
      And 查詢結果應包含 modified_gmt
      And 查詢結果應包含 slug
      And 查詢結果應包含 status
      And 查詢結果應包含 type
      And 查詢結果應包含 link
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 content rendered
      And 查詢結果應包含 content protected
      And 查詢結果應包含 excerpt rendered
      And 查詢結果應包含 author
      And 查詢結果應包含 featured_media
      And 查詢結果應包含 parent
      And 查詢結果應包含 menu_order
      And 查詢結果應包含 template
      And 查詢結果應包含 guid rendered
      And 查詢結果不應包含 title raw
      And 查詢結果不應包含 password

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 回傳 raw、password、generated_slug
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "edit"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 title raw
      And 查詢結果應包含 content raw
      And 查詢結果應包含 excerpt raw
      And 查詢結果應包含 password
      And 查詢結果應包含 generated_slug
      And 查詢結果應包含 permalink_template
      And 查詢結果應包含 guid raw

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 不包含 content、parent、menu_order、template
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "publish"
      When 系統過濾頁面 "PAGE-001" 的回應欄位，context "embed"，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 date
      And 查詢結果應包含 slug
      And 查詢結果應包含 type
      And 查詢結果應包含 link
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 excerpt rendered
      And 查詢結果應包含 author
      And 查詢結果應包含 featured_media
      And 查詢結果不應包含 content
      And 查詢結果不應包含 parent
      And 查詢結果不應包含 menu_order
      And 查詢結果不應包含 template
      And 查詢結果不應包含 meta
      And 查詢結果不應包含 guid
      And 查詢結果不應包含 status
