Feature: ForceDeleteCategory

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統永久刪除分類 "CAT-NONEXISTENT"
      Then 操作失敗

  Rule: 前置（參數）- categoryId 為必要參數

    Example: 未指定 categoryId 時操作失敗
      When 系統永久刪除分類 ""
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 分類應從資料庫中永久移除

    Example: 永久刪除分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統永久刪除分類 "CAT-001"
      Then 操作成功

  Rule: 後置（狀態）- 文章與該分類的關聯應自動移除

    Example: 刪除分類時文章關聯自動移除
      Given 系統中有分類 "CAT-001"，name "Technology"，count 3
      And 文章 "POST-001" 關聯分類 "CAT-001"
      When 系統永久刪除分類 "CAT-001"
      Then 操作成功
      And 文章 "POST-001" 不應關聯分類 "CAT-001"

  Rule: 後置（狀態）- 分類的所有 term_meta 應一併移除

    Example: 刪除分類時 term_meta 一併移除
      Given 系統中有分類 "CAT-001"，name "Technology"
      And 分類 "CAT-001" 有中繼資料 "custom_key" 值為 "custom_value"
      When 系統永久刪除分類 "CAT-001"
      Then 操作成功
      And 分類 "CAT-001" 的中繼資料應為空

  Rule: 後置（狀態）- 被刪除分類的子分類 parent 應歸零

    Example: 刪除父分類後子分類變為頂層
      Given 系統中有分類 "CAT-PARENT"，name "Parent Category"
      And 系統中有分類 "CAT-CHILD"，name "Child Category"，parent "CAT-PARENT"
      When 系統永久刪除分類 "CAT-PARENT"
      Then 操作成功
      And 分類 "CAT-CHILD" 的 parent 應為 0

  Rule: 後置（狀態）- 回傳被刪除分類的快照資訊

    Example: 回傳被刪除分類的快照
      Given 系統中有分類 "CAT-001"，name "Technology"，slug "technology"
      When 系統永久刪除分類 "CAT-001"
      Then 操作成功
      And 回傳結果的 deleted 應為 true
      And 回傳結果的 previous.name 應為 "Technology"
