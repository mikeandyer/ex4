Feature: RetrieveTaxonomy

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed；預設為 view

    Example: context 為無效值時操作失敗
      Given 系統中有已註冊公開分類法 "category"
      When 系統取得分類法 "category"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳基礎欄位

    Example: view context 回傳 category 的基礎欄位
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description     | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories | true         | post  | categories | wp/v2         |
      When 系統取得分類法 "category"，context "view"
      Then 操作成功
      And 查詢結果的 name 應為 "Categories"
      And 查詢結果的 slug 應為 "category"
      And 查詢結果的 description 應為 "Post categories"
      And 查詢結果的 hierarchical 應為 true
      And 查詢結果的 rest_base 應為 "categories"
      And 查詢結果的 rest_namespace 應為 "wp/v2"

  Rule: 後置（狀態）- edit context 應回傳所有欄位含進階管理欄位

    Example: edit context 額外包含 capabilities、labels、show_cloud、visibility
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description     | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories | true         | post  | categories | wp/v2         |
      When 系統取得分類法 "category"，context "edit"
      Then 操作成功
      And 查詢結果的 name 應為 "Categories"
      And 查詢結果的 slug 應為 "category"
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "labels"
      And 查詢結果應包含欄位 "show_cloud"
      And 查詢結果應包含欄位 "visibility"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 name、slug、rest_base、rest_namespace
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | description     | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | Post categories | true         | post  | categories | wp/v2         |
      When 系統取得分類法 "category"，context "embed"
      Then 操作成功
      And 查詢結果的 name 應為 "Categories"
      And 查詢結果的 slug 應為 "category"
      And 查詢結果的 rest_base 應為 "categories"
      And 查詢結果的 rest_namespace 應為 "wp/v2"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "hierarchical"

  Rule: 後置（狀態）- hierarchical 欄位應正確反映分類法的階層屬性

    Example: category 為階層式
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types | rest_base  | rest_namespace |
        | category | Categories | true         | post  | categories | wp/v2         |
      When 系統取得分類法 "category"，context "view"
      Then 操作成功
      And 查詢結果的 hierarchical 應為 true

    Example: post_tag 為非階層式
      Given 系統中有以下已註冊公開分類法：
        | slug     | name | hierarchical | types | rest_base | rest_namespace |
        | post_tag | Tags | false        | post  | tags      | wp/v2         |
      When 系統取得分類法 "post_tag"，context "view"
      Then 操作成功
      And 查詢結果的 hierarchical 應為 false
