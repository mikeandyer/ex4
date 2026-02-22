Feature: FilterResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Test Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      When 系統過濾區塊 "BLOCK-001" 的回應欄位，context "invalid"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位不包含 raw 與 password

    Example: view context 回傳 rendered 欄位
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Test Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      When 系統過濾區塊 "BLOCK-001" 的回應欄位，context "view"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含欄位 "title.rendered"
      And 查詢結果應包含欄位 "content.rendered"
      And 查詢結果不應包含欄位 "title.raw"
      And 查詢結果不應包含欄位 "content.raw"
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（狀態）- edit context 回傳所有欄位包含 raw 與 password

    Example: edit context 回傳完整欄位
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Test Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      When 系統過濾區塊 "BLOCK-001" 的回應欄位，context "edit"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含欄位 "title.raw"
      And 查詢結果應包含欄位 "content.raw"
      And 查詢結果應包含欄位 "password"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Test Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      When 系統過濾區塊 "BLOCK-001" 的回應欄位，context "embed"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "title.rendered"

  Rule: 後置（狀態）- embed context 不包含 content 欄位

    Example: embed context 不含 content
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Test Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      When 系統過濾區塊 "BLOCK-001" 的回應欄位，context "embed"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果不應包含欄位 "content"
