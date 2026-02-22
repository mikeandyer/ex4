Feature: FilterTaxonomyResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed

    Example: context 為無效值時操作失敗
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types |
        | category | Categories | true         | post  |
      When 系統依 context 過濾分類法回應欄位，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳基礎欄位

    Example: view context 回傳 name、slug、description、hierarchical、types、rest_base、rest_namespace
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description      | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories  | true         | post  | categories | wp/v2         |
      When 系統依 context 過濾分類法回應欄位，context "view"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field          | value           |
        | name           | Categories      |
        | slug           | category        |
        | description    | Post categories |
        | hierarchical   | true            |
        | rest_base      | categories      |
        | rest_namespace | wp/v2           |
      And 查詢結果不應包含欄位 "capabilities"
      And 查詢結果不應包含欄位 "labels"
      And 查詢結果不應包含欄位 "show_cloud"
      And 查詢結果不應包含欄位 "visibility"

  Rule: 後置（狀態）- edit context 應回傳所有欄位

    Example: edit context 包含 capabilities、labels、show_cloud、visibility
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description      | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories  | true         | post  | categories | wp/v2         |
      When 系統依 context 過濾分類法回應欄位，context "edit"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field          | value           |
        | name           | Categories      |
        | slug           | category        |
        | description    | Post categories |
        | hierarchical   | true            |
        | rest_base      | categories      |
        | rest_namespace | wp/v2           |
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "labels"
      And 查詢結果應包含欄位 "show_cloud"
      And 查詢結果應包含欄位 "visibility"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 name、slug、rest_base、rest_namespace
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description      | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories  | true         | post  | categories | wp/v2         |
      When 系統依 context 過濾分類法回應欄位，context "embed"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field          | value      |
        | name           | Categories |
        | slug           | category   |
        | rest_base      | categories |
        | rest_namespace | wp/v2      |
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "hierarchical"
      And 查詢結果不應包含欄位 "types"
      And 查詢結果不應包含欄位 "capabilities"
      And 查詢結果不應包含欄位 "labels"
      And 查詢結果不應包含欄位 "show_cloud"
      And 查詢結果不應包含欄位 "visibility"
