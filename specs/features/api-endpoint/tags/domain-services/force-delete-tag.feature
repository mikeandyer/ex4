Feature: ForceDeleteTag

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 標籤必須存在

    Example: 標籤不存在時操作失敗
      When 系統永久刪除標籤 "TAG-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  Rule: 前置（參數）- tag_id 為必填輸入

    Example: 提供已存在的 tag_id 進行刪除
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"
      When 系統永久刪除標籤 "TAG-001"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 標籤記錄應從資料庫中永久移除

    Example: 刪除後以相同 ID 查詢視為資源不存在
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統永久刪除標籤 "TAG-001"
      Then 操作成功
      And 以 ID "TAG-001" 查詢標籤應為不存在

  Rule: 後置（狀態）- 標籤的所有自訂中繼資料一併移除

    Example: 刪除標籤時 meta 一併移除
      Given 系統中有標籤 "TAG-001"，name "Technology"，meta_key "color"，meta_value "blue"
      When 系統永久刪除標籤 "TAG-001"
      Then 操作成功
      And 標籤 "TAG-001" 的 meta 應不存在

  Rule: 後置（狀態）- 所有文章與該標籤的關聯一併移除

    Example: 刪除標籤時文章關聯一併移除
      Given 系統中有標籤 "TAG-001"，name "Technology"，count 2
      And 文章 "POST-001" 關聯標籤 "TAG-001"
      And 文章 "POST-002" 關聯標籤 "TAG-001"
      When 系統永久刪除標籤 "TAG-001"
      Then 操作成功
      And 文章 "POST-001" 不應關聯標籤 "TAG-001"
      And 文章 "POST-002" 不應關聯標籤 "TAG-001"

  Rule: 後置（狀態）- 回傳 deleted 為 true 與被刪除標籤的完整資訊快照

    Example: 刪除回應包含 deleted 與 previous
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"
      When 系統永久刪除標籤 "TAG-001"
      Then 操作成功
      And 查詢結果的 deleted 應為 true
      And 查詢結果的 previous.name 應為 "Technology"
      And 查詢結果的 previous.slug 應為 "technology"
      And 查詢結果的 previous.description 應為 "Tech articles"
