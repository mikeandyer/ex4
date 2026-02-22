Feature: FilterListResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下佈景主題：
      | stylesheet | status   | name     | version |
      | mytheme    | active   | My Theme | 1.0.0   |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      When 系統過濾佈景主題列表回應欄位，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳完整欄位含 rendered

    Example: view context 回傳完整欄位
      When 系統過濾佈景主題列表回應欄位，context "view"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "stylesheet"、"template"、"name.rendered"、"status"、"is_block_theme"、"version"、"screenshot"、"author.rendered"、"description.rendered"、"tags.rendered"、"stylesheet_uri"、"template_uri"
      And 查詢結果的第 1 筆不應包含欄位 "name.raw"、"description.raw"、"author.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位含 rendered 與 raw

    Example: edit context 回傳含 raw 欄位
      When 系統過濾佈景主題列表回應欄位，context "edit"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "name.rendered"、"name.raw"、"description.rendered"、"description.raw"、"author.rendered"、"author.raw"、"tags.rendered"、"tags.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      When 系統過濾佈景主題列表回應欄位，context "embed"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "stylesheet"、"template"、"name"
      And 查詢結果的第 1 筆不應包含欄位 "description"、"author"、"version"、"theme_supports"

  Rule: 後置（狀態）- theme_supports 僅對 active 佈景主題回傳實際值

    Example: active 佈景主題回傳 theme_supports
      When 系統過濾佈景主題列表回應欄位，context "view"
      Then 操作成功
      And 查詢結果中 stylesheet 為 "mytheme" 的應包含 theme_supports 實際值
