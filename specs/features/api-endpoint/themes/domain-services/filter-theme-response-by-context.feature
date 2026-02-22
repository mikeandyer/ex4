Feature: FilterThemeResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳完整欄位含 rendered

    Example: view context 回傳完整欄位
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"，version "1.0.0"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "view"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet"、"template"、"name.rendered"、"status"、"is_block_theme"、"version"、"screenshot"、"author.rendered"、"description.rendered"、"tags.rendered"、"theme_supports"、"stylesheet_uri"、"template_uri"
      And 查詢結果不應包含欄位 "name.raw"、"description.raw"、"author.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位含 rendered 與 raw

    Example: edit context 回傳含 raw 欄位
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "name.rendered"、"name.raw"、"description.rendered"、"description.raw"、"author.rendered"、"author.raw"、"tags.rendered"、"tags.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet"、"template"、"name"
      And 查詢結果不應包含欄位 "description"、"author"、"version"、"theme_supports"

  Rule: 後置（狀態）- theme_supports 僅對 active 佈景主題回傳實際功能支援資訊

    Example: active 佈景主題回傳 theme_supports 實際值
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "view"
      Then 操作成功
      And 查詢結果的 theme_supports 應包含實際功能支援資訊

    Example: inactive 佈景主題不回傳 theme_supports 實際值
      Given 系統中有佈景主題 "twentytwenty"，status "inactive"，name "Twenty Twenty"
      When 系統過濾佈景主題回應欄位，stylesheet "twentytwenty"，context "view"
      Then 操作成功
      And 查詢結果的 theme_supports 不應包含實際功能支援資訊

  Rule: 後置（狀態）- 子佈景主題的 template 欄位指向父佈景主題

    Example: 子佈景主題 template 指向父佈景主題
      Given 系統中有佈景主題 "mytheme-child"，status "active"，template "mytheme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme-child"，context "view"
      Then 操作成功
      And 查詢結果的 template 應為 "mytheme"

  Rule: 後置（狀態）- 非子佈景主題的 template 等於自身的 stylesheet

    Example: 非子佈景主題 template 等於自身
      Given 系統中有佈景主題 "mytheme"，status "active"，template "mytheme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"，context "view"
      Then 操作成功
      And 查詢結果的 template 應為 "mytheme"

  Rule: 後置（狀態）- 未指定 context 時預設為 view

    Example: 預設 context 為 view
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"
      When 系統過濾佈景主題回應欄位，stylesheet "mytheme"
      Then 操作成功
      And 查詢結果應包含欄位 "name.rendered"
      And 查詢結果不應包含欄位 "name.raw"
