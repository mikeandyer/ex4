Feature: FilterPostTypeByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳基本結構欄位

    Example: view context 回傳 post 類型的基本資訊
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false，rest_base "posts"
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "view"
      Then 操作成功
      And 查詢結果的 name 應為 "Posts"
      And 查詢結果的 slug 應為 "post"
      And 查詢結果的 hierarchical 應為 false
      And 查詢結果的 rest_base 應為 "posts"

  Rule: 後置（狀態）- view context 不應包含 viewable、capabilities、supports、labels、visibility

    Example: view context 不含系統配置欄位
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "view"
      Then 操作成功
      And 查詢結果不應包含 viewable 欄位
      And 查詢結果不應包含 capabilities 欄位
      And 查詢結果不應包含 supports 欄位
      And 查詢結果不應包含 labels 欄位
      And 查詢結果不應包含 visibility 欄位

  Rule: 後置（狀態）- edit context 應回傳所有欄位

    Example: edit context 回傳含系統配置的完整資訊
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "edit"
      Then 操作成功
      And 查詢結果的 name 應為 "Posts"
      And 查詢結果應包含 viewable 欄位
      And 查詢結果應包含 capabilities 欄位
      And 查詢結果應包含 supports 欄位
      And 查詢結果應包含 labels 欄位
      And 查詢結果應包含 visibility 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳精簡識別資訊
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false，rest_base "posts"
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "embed"
      Then 操作成功
      And 查詢結果的 name 應為 "Posts"
      And 查詢結果的 slug 應為 "post"
      And 查詢結果的 rest_base 應為 "posts"
      And 查詢結果不應包含 description 欄位
      And 查詢結果不應包含 hierarchical 欄位
      And 查詢結果不應包含 taxonomies 欄位
      And 查詢結果不應包含 has_archive 欄位

  Rule: 後置（狀態）- taxonomies 陣列應僅包含 show_in_rest 為 true 的關聯分類法

    Example: post 類型的 taxonomies 含 category 和 post_tag
      Given 系統中有文章類型 "post"，name "Posts"，hierarchical false，taxonomies ["category", "post_tag"]
      When 系統依 context 過濾文章類型 "post" 的回傳欄位，context "view"
      Then 操作成功
      And 查詢結果的 taxonomies 應包含 "category"
      And 查詢結果的 taxonomies 應包含 "post_tag"
