Feature: FilterTagResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed

    Example: context 為無效值時操作失敗
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"，count 5
      When 系統依 context 過濾標籤 "TAG-001" 回應欄位，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳完整欄位

    Example: view context 回傳 id、count、description、link、name、slug、taxonomy、meta
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"，count 5，taxonomy "post_tag"
      When 系統依 context 過濾標籤 "TAG-001" 回應欄位，context "view"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field       | value         |
        | id          | TAG-001       |
        | name        | Technology    |
        | slug        | technology    |
        | description | Tech articles |
        | taxonomy    | post_tag      |
        | count       | 5             |

  Rule: 後置（狀態）- edit context 應回傳完整欄位

    Example: edit context 回傳 id、count、description、link、name、slug、taxonomy、meta
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"，count 5，taxonomy "post_tag"
      When 系統依 context 過濾標籤 "TAG-001" 回應欄位，context "edit"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field       | value         |
        | id          | TAG-001       |
        | name        | Technology    |
        | slug        | technology    |
        | description | Tech articles |
        | taxonomy    | post_tag      |
        | count       | 5             |

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 id、link、name、slug、taxonomy
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"，count 5，taxonomy "post_tag"
      When 系統依 context 過濾標籤 "TAG-001" 回應欄位，context "embed"
      Then 操作成功
      And 查詢結果應包含以下欄位：
        | field    | value      |
        | id       | TAG-001    |
        | name     | Technology |
        | slug     | technology |
        | taxonomy | post_tag   |
      And 查詢結果不應包含欄位 "count"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "meta"
