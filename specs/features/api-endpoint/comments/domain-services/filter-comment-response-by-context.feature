Feature: FilterCommentResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統過濾留言 "COMMENT-001" 的回應欄位，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳標準欄位不包含敏感欄位

    Example: view context 回傳標準欄位
      Given 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統過濾留言 "COMMENT-001" 的回應欄位，context "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "author_name"
      And 查詢結果應包含欄位 "author_url"
      And 查詢結果應包含欄位 "content.rendered"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "post"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果不應包含欄位 "author_email"
      And 查詢結果不應包含欄位 "author_ip"
      And 查詢結果不應包含欄位 "author_user_agent"
      And 查詢結果不應包含欄位 "content.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位包含敏感欄位

    Example: edit context 回傳完整欄位
      Given 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統過濾留言 "COMMENT-001" 的回應欄位，context "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "author_email"
      And 查詢結果應包含欄位 "author_ip"
      And 查詢結果應包含欄位 "author_user_agent"
      And 查詢結果應包含欄位 "content.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統過濾留言 "COMMENT-001" 的回應欄位，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "author_name"
      And 查詢結果應包含欄位 "author_url"
      And 查詢結果應包含欄位 "content.rendered"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "type"
      And 查詢結果不應包含欄位 "author_email"
      And 查詢結果不應包含欄位 "status"
      And 查詢結果不應包含欄位 "post"
      And 查詢結果不應包含欄位 "date_gmt"
      And 查詢結果不應包含欄位 "meta"
