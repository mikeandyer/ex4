Feature: FilterCategoryResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統過濾分類 "CAT-001" 的回應欄位，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳完整欄位

    Example: view context 回傳完整欄位
      Given 系統中有分類 "CAT-001"，name "Technology"，description "Tech articles"，parent 0
      When 系統過濾分類 "CAT-001" 的回應欄位，context "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "count"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "taxonomy"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "meta"

  Rule: 後置（狀態）- edit context 回傳完整欄位

    Example: edit context 回傳完整欄位
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統過濾分類 "CAT-001" 的回應欄位，context "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "count"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "taxonomy"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "meta"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統過濾分類 "CAT-001" 的回應欄位，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "taxonomy"

  Rule: 後置（狀態）- embed context 不包含 description、count、parent、meta

    Example: embed context 不含詳細欄位
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統過濾分類 "CAT-001" 的回應欄位，context "embed"
      Then 操作成功
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "count"
      And 查詢結果不應包含欄位 "parent"
      And 查詢結果不應包含欄位 "meta"
