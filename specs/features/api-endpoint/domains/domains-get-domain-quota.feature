Feature: 查詢網域配額
  作為用戶
  我想要查詢網域配額資訊
  以便了解還能驗證多少個網域

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法查詢配額
      When 未認證用戶查詢網域配額
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 免費用戶基礎配額為 2 個網域
    Example: 無付費網站的用戶有 2 個配額
      Given 用戶 "Alice" 擁有 0 個付費網站
      When 用戶 "Alice" 查詢網域配額
      Then 操作成功
      And 查詢結果應包含：
        | total | used | remaining |
        | 2     | 0    | 2         |

  Rule: 後置（回應）- 每個付費網站增加 2 個配額
    Example: 擁有 1 個付費網站的用戶有 4 個配額
      Given 用戶 "Alice" 擁有 1 個付費網站
      When 用戶 "Alice" 查詢網域配額
      Then 操作成功
      And 查詢結果應包含：
        | total | used | remaining |
        | 4     | 0    | 4         |

    Example: 擁有 2 個付費網站的用戶有 6 個配額
      Given 用戶 "Alice" 擁有 2 個付費網站
      When 用戶 "Alice" 查詢網域配額
      Then 操作成功
      And 查詢結果應包含：
        | total | used | remaining |
        | 6     | 0    | 6         |

  Rule: 後置（回應）- 已使用配額應反映已驗證網域數
    Example: 已驗證 1 個網域的用戶
      Given 用戶 "Alice" 擁有 0 個付費網站
      And 用戶 "Alice" 已驗證 1 個網域
      When 用戶 "Alice" 查詢網域配額
      Then 操作成功
      And 查詢結果應包含：
        | total | used | remaining |
        | 2     | 1    | 1         |
