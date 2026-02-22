Feature: ListFontCollections

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |
      | Dave    | CONTRIBUTOR   |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統查詢字型集合列表，requesterId 為匿名，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法查詢字型集合列表
      When 系統查詢字型集合列表，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢字型集合列表
      When 系統查詢字型集合列表，requesterId "Charlie"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢字型集合列表
      When 系統查詢字型集合列表，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- page 若提供必須為正整數

    Example: page 為 0 時操作失敗
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"，page 0，per_page 10
      Then 操作失敗

  Rule: 前置（參數）- per_page 若提供必須為正整數

    Example: per_page 為 0 時操作失敗
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"，page 1，per_page 0
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 從已註冊的字型集合中進行分頁回傳指定頁面的結果

    Example: 分頁回傳字型集合列表
      Given 系統中已註冊以下字型集合：
        | slug             | name              |
        | google-fonts     | Google Fonts      |
        | adobe-fonts      | Adobe Fonts       |
        | custom-fonts     | Custom Fonts      |
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"，page 1，per_page 2
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 totalPages 應為 2
      And 查詢結果應包含 2 筆記錄

  Rule: 後置（狀態）- 若無已註冊的字型集合回傳空陣列

    Example: 無字型集合時回傳空陣列
      Given 系統中無已註冊的字型集合
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果應為空陣列
      And 查詢結果的 total 應為 0

  Rule: 後置（狀態）- 每筆記錄包含完整欄位

    Example: 回傳記錄包含完整欄位
      Given 系統中已註冊以下字型集合：
        | slug         | name         | description          |
        | google-fonts | Google Fonts | Free fonts by Google |
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "slug"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆應包含欄位 "description"
      And 查詢結果第 1 筆應包含欄位 "font_families"
      And 查詢結果第 1 筆應包含欄位 "categories"

  Rule: 後置（狀態）- page 預設為 1 且 per_page 預設為 10

    Example: 預設分頁參數
      Given 系統中已註冊以下字型集合：
        | slug         | name         |
        | google-fonts | Google Fonts |
      When 系統查詢字型集合列表，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 page 應為 1
      And 查詢結果的 per_page 應為 10
