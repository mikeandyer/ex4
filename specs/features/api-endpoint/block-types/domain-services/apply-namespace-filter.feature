Feature: ApplyNamespaceFilter

  # ========== 前置條件 ==========

  Rule: 前置（參數）- namespace 若提供必須為字串

    Example: namespace 為非字串時操作失敗
      When 系統從 registry 取得區塊類型並套用命名空間篩選，namespace 123
      Then 操作失敗

  Rule: 前置（參數）- 本服務 namespace 為可選參數

    Example: 不提供 namespace 直接呼叫
      Given 系統中已註冊以下區塊類型：
        | name               | title     |
        | core/paragraph     | Paragraph |
      When 系統從 registry 取得區塊類型並套用命名空間篩選
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未提供 namespace 時回傳所有已註冊的區塊類型

    Example: 回傳所有已註冊的區塊類型
      Given 系統中已註冊以下區塊類型：
        | name               | title     |
        | core/paragraph     | Paragraph |
        | core/heading       | Heading   |
        | my-plugin/custom   | Custom    |
      When 系統從 registry 取得區塊類型並套用命名空間篩選
      Then 操作成功
      And 查詢結果應包含 3 筆區塊類型
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"
      And 查詢結果應包含區塊類型 "my-plugin/custom"

  Rule: 後置（狀態）- 提供 namespace 時僅回傳該命名空間下的區塊類型

    Example: 篩選特定命名空間的區塊類型
      Given 系統中已註冊以下區塊類型：
        | name               | title     |
        | core/paragraph     | Paragraph |
        | core/heading       | Heading   |
        | my-plugin/custom   | Custom    |
      When 系統從 registry 取得區塊類型並套用命名空間篩選，namespace "core"
      Then 操作成功
      And 查詢結果應包含 2 筆區塊類型
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"

  Rule: 後置（狀態）- 命名空間下無任何區塊類型時回傳空陣列

    Example: 命名空間下無區塊類型
      Given 系統中已註冊以下區塊類型：
        | name               | title     |
        | core/paragraph     | Paragraph |
      When 系統從 registry 取得區塊類型並套用命名空間篩選，namespace "nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 筆區塊類型
