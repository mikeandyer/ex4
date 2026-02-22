Feature: BuildPostTypeListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      When 系統組裝文章類型列表回應，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 僅回傳 show_in_rest 為 true 的文章類型

    Example: 回傳內建文章類型 post、page、attachment
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果應包含 slug "post"
      And 查詢結果應包含 slug "page"
      And 查詢結果應包含 slug "attachment"

  Rule: 後置（狀態）- 回傳格式應為以 slug 為 key 的 JSON 物件

    Example: 回傳以 slug 為 key 的物件格式
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果格式應為以 slug 為 key 的物件

  Rule: 後置（狀態）- view context 應回傳基本結構欄位

    Example: view context 回傳 post 類型基本資訊
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果 "post" 的 name 應為 "Posts"
      And 查詢結果 "post" 的 slug 應為 "post"
      And 查詢結果 "post" 的 hierarchical 應為 false
      And 查詢結果 "post" 的 rest_base 應為 "posts"
      And 查詢結果 "post" 不應包含 capabilities 欄位

    Example: view context 回傳 page 類型基本資訊
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果 "page" 的 name 應為 "Pages"
      And 查詢結果 "page" 的 hierarchical 應為 true

  Rule: 後置（狀態）- edit context 應額外包含 viewable、capabilities、supports、labels、visibility

    Example: edit context 回傳含系統配置的完整資訊
      When 系統組裝文章類型列表回應，context "edit"
      Then 操作成功
      And 查詢結果 "post" 應包含 viewable 欄位
      And 查詢結果 "post" 應包含 capabilities 欄位
      And 查詢結果 "post" 應包含 supports 欄位
      And 查詢結果 "post" 應包含 labels 欄位
      And 查詢結果 "post" 應包含 visibility 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳精簡識別資訊
      When 系統組裝文章類型列表回應，context "embed"
      Then 操作成功
      And 查詢結果 "post" 的 name 應為 "Posts"
      And 查詢結果 "post" 的 slug 應為 "post"
      And 查詢結果 "post" 的 rest_base 應為 "posts"
      And 查詢結果 "post" 不應包含 description 欄位
      And 查詢結果 "post" 不應包含 hierarchical 欄位
      And 查詢結果 "post" 不應包含 taxonomies 欄位

  Rule: 後置（狀態）- taxonomies 陣列應僅包含 show_in_rest 為 true 的關聯分類法

    Example: post 類型的 taxonomies 包含 category 和 post_tag
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果 "post" 的 taxonomies 應包含 "category"
      And 查詢結果 "post" 的 taxonomies 應包含 "post_tag"

    Example: page 類型的 taxonomies 為空陣列
      When 系統組裝文章類型列表回應，context "view"
      Then 操作成功
      And 查詢結果 "page" 的 taxonomies 應為空陣列
