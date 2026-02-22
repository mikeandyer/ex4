Feature: BuildPaginatedRevisionList

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 預設依 date 降序排列

    Example: 修訂版本依建立時間降序排列
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有以下修訂版本：
        | revision_id | date                |
        | REV-001     | 2025-01-01T10:00:00 |
        | REV-002     | 2025-01-02T10:00:00 |
        | REV-003     | 2025-01-03T10:00:00 |
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42
      Then 操作成功
      And 查詢結果的第 1 筆修訂版本 ID 應為 "REV-003"
      And 查詢結果的第 2 筆修訂版本 ID 應為 "REV-002"
      And 查詢結果的第 3 筆修訂版本 ID 應為 "REV-001"

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 預設分頁參數
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有 3 筆修訂版本
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42
      Then 操作成功
      And 查詢結果的筆數應為 3
      And 查詢結果的 total 應為 3
      And 查詢結果的 total_pages 應為 1

  Rule: 後置（狀態）- 回應應包含總筆數與總頁數

    Example: 分頁計算正確
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有 15 筆修訂版本
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，per_page 10，page 1
      Then 操作成功
      And 查詢結果的筆數應為 10
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 2

  Rule: 後置（狀態）- 父模板組件無修訂版本時回傳空陣列

    Example: 無修訂版本時回傳空陣列
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 無修訂版本
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42
      Then 操作成功
      And 查詢結果的筆數應為 0

  Rule: 後置（狀態）- view context 回傳 rendered 欄位

    Example: view context 回傳 rendered 欄位
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有以下修訂版本：
        | revision_id | title    | content              |
        | REV-001     | Header v1 | <!-- wp:paragraph --> |
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，context "view"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "id"、"parent"、"author"、"date"、"date_gmt"、"modified"、"modified_gmt"、"slug"、"guid"、"title.rendered"、"content.rendered"
      And 查詢結果的第 1 筆不應包含欄位 "title.raw"、"content.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 回傳含 raw 欄位
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有以下修訂版本：
        | revision_id | title    | content              |
        | REV-001     | Header v1 | <!-- wp:paragraph --> |
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，context "edit"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "title.raw"、"content.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有以下修訂版本：
        | revision_id | title    |
        | REV-001     | Header v1 |
      When 系統查詢模板組件修訂版本列表，parent_wp_id 42，context "embed"
      Then 操作成功
      And 查詢結果的第 1 筆應包含欄位 "id"、"parent"、"author"、"date"
      And 查詢結果的第 1 筆不應包含欄位 "content.rendered"、"title.rendered"、"slug"、"guid"
