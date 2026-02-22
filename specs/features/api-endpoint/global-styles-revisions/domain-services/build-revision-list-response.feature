Feature: BuildRevisionListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 與 page 須為正整數

    Example: per_page 為 0 時操作失敗
      Given 系統中有全域樣式 "GS-001"
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表，per_page 0，page 1
      Then 操作失敗
      And 錯誤訊息應為 "invalid per_page parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 預設依日期與 ID 降序排列

    Example: 修訂版本依日期降序排列
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-001"，作者 "Alice"，建立日期 "2025-01-01T10:00:00"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-002"，作者 "Alice"，建立日期 "2025-01-02T10:00:00"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-003"，作者 "Alice"，建立日期 "2025-01-03T10:00:00"
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果第 1 筆應為修訂版本 "REV-003"
      And 查詢結果第 2 筆應為修訂版本 "REV-002"
      And 查詢結果第 3 筆應為修訂版本 "REV-001"

  Rule: 後置（狀態）- 若無修訂版本應回傳空陣列

    Example: 全域樣式無修訂版本時回傳空陣列
      Given 系統中有全域樣式 "GS-001"
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 未指定分頁參數時使用預設值
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有 15 筆修訂版本
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本
      And 查詢結果的總筆數應為 15
      And 查詢結果的總頁數應為 2

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: 指定 offset 跳過前 2 筆
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有 5 筆修訂版本
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表，offset 2，per_page 10
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本

  Rule: 後置（狀態）- 每筆修訂版本的 styles 與 settings 為建立時的快照

    Example: 修訂版本包含 styles 與 settings 快照
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-001"，作者 "Alice"，settings color palette "blue"，styles color background "white"
      When 系統查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果第 1 筆應包含 settings 欄位
      And 查詢結果第 1 筆應包含 styles 欄位
