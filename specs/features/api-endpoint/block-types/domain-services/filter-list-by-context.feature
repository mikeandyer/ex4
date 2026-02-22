Feature: FilterListByContext

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效 context 時操作失敗
      Given 系統中已註冊以下區塊類型：
        | name           | title     |
        | core/paragraph | Paragraph |
      When 系統依 context 過濾區塊類型列表欄位，context "invalid"
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統依 context 過濾區塊類型列表欄位，context <context>
      Then 操作失敗

      Examples:
        | 缺少參數 | context |
        | context  |         |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳完整欄位

    Example: view context 回傳完整欄位
      Given 系統中已註冊以下區塊類型：
        | name           | title     | description       | category | is_dynamic |
        | core/paragraph | Paragraph | A paragraph block | text     | false      |
      When 系統依 context 過濾區塊類型列表欄位，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "api_version"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆應包含欄位 "title"
      And 查詢結果第 1 筆應包含欄位 "description"
      And 查詢結果第 1 筆應包含欄位 "icon"
      And 查詢結果第 1 筆應包含欄位 "category"
      And 查詢結果第 1 筆應包含欄位 "keywords"
      And 查詢結果第 1 筆應包含欄位 "parent"
      And 查詢結果第 1 筆應包含欄位 "ancestor"
      And 查詢結果第 1 筆應包含欄位 "supports"
      And 查詢結果第 1 筆應包含欄位 "attributes"
      And 查詢結果第 1 筆應包含欄位 "is_dynamic"
      And 查詢結果第 1 筆應包含欄位 "textdomain"

  Rule: 後置（狀態）- edit context 回傳所有欄位包含腳本與樣式 handles

    Example: edit context 回傳額外欄位
      Given 系統中已註冊以下區塊類型：
        | name           | title     |
        | core/paragraph | Paragraph |
      When 系統依 context 過濾區塊類型列表欄位，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "api_version"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆應包含欄位 "title"
      And 查詢結果第 1 筆應包含欄位 "description"
      And 查詢結果第 1 筆應包含欄位 "editor_script_handles"
      And 查詢結果第 1 筆應包含欄位 "script_handles"
      And 查詢結果第 1 筆應包含欄位 "view_script_handles"
      And 查詢結果第 1 筆應包含欄位 "editor_style_handles"
      And 查詢結果第 1 筆應包含欄位 "style_handles"
      And 查詢結果第 1 筆應包含欄位 "view_style_handles"
      And 查詢結果第 1 筆應包含欄位 "variations"
      And 查詢結果第 1 筆應包含欄位 "block_hooks"
      And 查詢結果第 1 筆應包含欄位 "example"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中已註冊以下區塊類型：
        | name           | title     | description       | category | is_dynamic |
        | core/paragraph | Paragraph | A paragraph block | text     | false      |
      When 系統依 context 過濾區塊類型列表欄位，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "api_version"
      And 查詢結果第 1 筆應包含欄位 "title"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆不應包含欄位 "description"
      And 查詢結果第 1 筆不應包含欄位 "attributes"
      And 查詢結果第 1 筆不應包含欄位 "supports"
      And 查詢結果第 1 筆不應包含欄位 "category"
      And 查詢結果第 1 筆不應包含欄位 "is_dynamic"
