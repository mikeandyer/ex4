Feature: ResolveBlockType

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 以 namespace/name 格式查詢時區塊類型必須已註冊

    Example: 區塊類型未註冊時操作失敗
      When 系統解析區塊類型，blockName "core/nonexistent"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "block type not found"

  Rule: 前置（狀態）- 以命名空間查詢時該命名空間下必須有已註冊的區塊類型

    Example: 命名空間下無區塊類型時操作失敗
      Given 系統中已註冊以下區塊類型：
        | name           | title     |
        | core/paragraph | Paragraph |
      When 系統解析區塊類型，blockName "nonexistent"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "namespace not found"

  Rule: 前置（參數）- block_name 為必填

    Example: 未提供 block_name 時操作失敗
      When 系統解析區塊類型，blockName ""，context "view"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 view、edit 或 embed 之一

    Example: 無效 context 時操作失敗
      Given 系統中已註冊以下區塊類型：
        | name           | title     |
        | core/paragraph | Paragraph |
      When 系統解析區塊類型，blockName "core/paragraph"，context "invalid"
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統解析區塊類型，blockName <blockName>，context <context>
      Then 操作失敗

      Examples:
        | 缺少參數  | blockName        | context |
        | blockName |                  | "view"  |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳完整欄位

    Example: view context 回傳完整區塊類型資訊
      Given 系統中已註冊以下區塊類型：
        | name           | title     | description       | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | A paragraph block | text     | false      | 3           |
      When 系統解析區塊類型，blockName "core/paragraph"，context "view"
      Then 操作成功
      And 查詢結果的 name 應為 "core/paragraph"
      And 查詢結果的 title 應為 "Paragraph"
      And 查詢結果的 description 應為 "A paragraph block"
      And 查詢結果的 category 應為 "text"
      And 查詢結果的 is_dynamic 應為 false
      And 查詢結果的 api_version 應為 3
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果應包含欄位 "supports"
      And 查詢結果應包含欄位 "keywords"
      And 查詢結果應包含欄位 "textdomain"

  Rule: 後置（狀態）- edit context 回傳所有欄位包含腳本樣式與變體

    Example: edit context 回傳額外欄位
      Given 系統中已註冊以下區塊類型：
        | name           | title     |
        | core/paragraph | Paragraph |
      When 系統解析區塊類型，blockName "core/paragraph"，context "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "provides_context"
      And 查詢結果應包含欄位 "uses_context"
      And 查詢結果應包含欄位 "editor_script_handles"
      And 查詢結果應包含欄位 "script_handles"
      And 查詢結果應包含欄位 "view_script_handles"
      And 查詢結果應包含欄位 "editor_style_handles"
      And 查詢結果應包含欄位 "style_handles"
      And 查詢結果應包含欄位 "view_style_handles"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "variations"
      And 查詢結果應包含欄位 "block_hooks"
      And 查詢結果應包含欄位 "example"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中已註冊以下區塊類型：
        | name           | title     | description       | category | is_dynamic |
        | core/paragraph | Paragraph | A paragraph block | text     | false      |
      When 系統解析區塊類型，blockName "core/paragraph"，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "api_version"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "name"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "attributes"
      And 查詢結果不應包含欄位 "supports"
      And 查詢結果不應包含欄位 "category"
      And 查詢結果不應包含欄位 "is_dynamic"

  Rule: 後置（狀態）- parent 為 null 表示無父區塊限制

    Example: 無父區塊限制的區塊類型
      Given 系統中已註冊以下區塊類型：
        | name           | title     | parent |
        | core/paragraph | Paragraph |        |
      When 系統解析區塊類型，blockName "core/paragraph"，context "view"
      Then 操作成功
      And 查詢結果的 parent 應為 null

  Rule: 後置（狀態）- parent 為陣列時限制允許的父區塊

    Example: 有父區塊限制的區塊類型
      Given 系統中已註冊以下區塊類型：
        | name           | title  | parent       |
        | core/column    | Column | core/columns |
      When 系統解析區塊類型，blockName "core/column"，context "view"
      Then 操作成功
      And 查詢結果的 parent 應包含 "core/columns"

  Rule: 後置（狀態）- is_dynamic 正確反映區塊是否為動態渲染

    Example: 動態區塊
      Given 系統中已註冊以下區塊類型：
        | name                | title        | is_dynamic |
        | core/latest-posts   | Latest Posts | true       |
      When 系統解析區塊類型，blockName "core/latest-posts"，context "view"
      Then 操作成功
      And 查詢結果的 is_dynamic 應為 true

    Example: 靜態區塊
      Given 系統中已註冊以下區塊類型：
        | name           | title     | is_dynamic |
        | core/paragraph | Paragraph | false      |
      When 系統解析區塊類型，blockName "core/paragraph"，context "view"
      Then 操作成功
      And 查詢結果的 is_dynamic 應為 false
