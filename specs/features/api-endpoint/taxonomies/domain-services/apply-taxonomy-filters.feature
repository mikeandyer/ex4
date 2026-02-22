Feature: ApplyTaxonomyFilters

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- type 為選填的文章類型 slug

    Example: 未指定 type 時回傳所有公開分類法
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | post     |
        | post_tag | Tags       | false        | post     |
      When 系統對分類法集合套用篩選
      Then 操作成功
      And 查詢結果應包含 2 筆分類法

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 僅回傳公開的分類法

    Example: 非公開分類法不在結果中
      Given 系統中有以下已註冊分類法：
        | slug         | name        | show_in_rest | types |
        | category     | Categories  | true         | post  |
        | post_tag     | Tags        | true         | post  |
        | nav_menu     | Nav Menus   | false        | none  |
      When 系統對分類法集合套用篩選
      Then 操作成功
      And 查詢結果應包含 2 筆分類法

  Rule: 後置（狀態）- 指定 type 時僅回傳 types 包含該文章類型的分類法

    Example: 依 post 類型篩選
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | post     |
        | post_tag | Tags       | false        | post     |
      When 系統對分類法集合套用篩選，type "post"
      Then 操作成功
      And 查詢結果應包含 2 筆分類法

  Rule: 後置（狀態）- 內建公開分類法包含 category 與 post_tag

    Example: 內建分類法包含 category 和 post_tag
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types |
        | category | Categories | true         | post  |
        | post_tag | Tags       | false        | post  |
      When 系統對分類法集合套用篩選
      Then 操作成功
      And 查詢結果應包含 slug "category" 的分類法
      And 查詢結果應包含 slug "post_tag" 的分類法

  Rule: 後置（狀態）- 回傳格式為以 slug 為 key 的物件

    Example: 回傳以 slug 為 key 的物件格式
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types |
        | category | Categories | true         | post  |
        | post_tag | Tags       | false        | post  |
      When 系統對分類法集合套用篩選
      Then 操作成功
      And 查詢結果的 key "category" 的 name 應為 "Categories"
      And 查詢結果的 key "post_tag" 的 name 應為 "Tags"

  Rule: 後置（狀態）- 篩選結果為空時回傳空物件

    Example: 無匹配分類法時回傳空物件
      Given 系統中有以下已註冊公開分類法：
        | slug     | name       | hierarchical | types |
        | category | Categories | true         | post  |
      When 系統對分類法集合套用篩選，type "page"
      Then 操作成功
      And 查詢結果應為空物件
