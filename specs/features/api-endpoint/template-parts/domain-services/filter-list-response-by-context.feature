Feature: FilterListResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，content "<!-- wp:paragraph -->"
      When 系統過濾模板組件列表回應欄位，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳標準欄位且 title 與 content 包含 rendered

    Example: view context 回傳 rendered 欄位
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，content "<!-- wp:paragraph -->"
      When 系統過濾模板組件列表回應欄位，context "view"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "title.rendered"、"content.rendered"
      And 查詢結果的第 1 筆不應包含欄位 "title.raw"、"content.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位含 rendered 與 raw

    Example: edit context 回傳含 raw 欄位
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，content "<!-- wp:paragraph -->"
      When 系統過濾模板組件列表回應欄位，context "edit"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "title.rendered"、"title.raw"、"content.rendered"、"content.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，content "<!-- wp:paragraph -->"
      When 系統過濾模板組件列表回應欄位，context "embed"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "id"、"slug"、"theme"、"area"
      And 查詢結果的第 1 筆不應包含欄位 "content.rendered"、"content.raw"
