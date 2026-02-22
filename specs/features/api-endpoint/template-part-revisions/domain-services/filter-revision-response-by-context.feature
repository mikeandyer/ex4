Feature: FilterRevisionResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      Given 系統中有模板組件修訂版本 "REV-001"，title "Header v1"，content "<!-- wp:paragraph -->"
      When 系統過濾修訂版本回應欄位，revision_id "REV-001"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位

    Example: view context 回傳 rendered 欄位
      Given 系統中有模板組件修訂版本 "REV-001"，title "Header v1"，content "<!-- wp:paragraph -->"
      When 系統過濾修訂版本回應欄位，revision_id "REV-001"，context "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"、"parent"、"author"、"date"、"date_gmt"、"modified"、"modified_gmt"、"slug"、"guid"、"title.rendered"、"content.rendered"
      And 查詢結果不應包含欄位 "title.raw"、"content.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 回傳含 raw 欄位
      Given 系統中有模板組件修訂版本 "REV-001"，title "Header v1"，content "<!-- wp:paragraph -->"
      When 系統過濾修訂版本回應欄位，revision_id "REV-001"，context "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"、"parent"、"author"、"date"、"date_gmt"、"modified"、"modified_gmt"、"slug"、"guid"、"title.rendered"、"title.raw"、"content.rendered"、"content.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有模板組件修訂版本 "REV-001"，title "Header v1"，content "<!-- wp:paragraph -->"
      When 系統過濾修訂版本回應欄位，revision_id "REV-001"，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"、"parent"、"author"、"date"
      And 查詢結果不應包含欄位 "content.rendered"、"title.rendered"、"slug"、"guid"、"modified"

  Rule: 後置（狀態）- 未指定 context 時預設為 view

    Example: 預設 context 為 view
      Given 系統中有模板組件修訂版本 "REV-001"，title "Header v1"，content "<!-- wp:paragraph -->"
      When 系統過濾修訂版本回應欄位，revision_id "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title.rendered"、"content.rendered"
      And 查詢結果不應包含欄位 "title.raw"、"content.raw"
