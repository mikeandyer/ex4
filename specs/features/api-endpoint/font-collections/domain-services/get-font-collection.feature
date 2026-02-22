Feature: GetFontCollection

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統查詢字型集合 "google-fonts"，requesterId 為匿名，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法查詢字型集合
      When 系統查詢字型集合 "google-fonts"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢字型集合
      When 系統查詢字型集合 "google-fonts"，requesterId "Charlie"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢字型集合
      When 系統查詢字型集合 "google-fonts"，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的字型集合必須為已註冊的字型集合

    Example: 字型集合不存在時操作失敗
      When 系統查詢字型集合 "nonexistent-fonts"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "font collection not found"

  Rule: 前置（參數）- slug 為必填

    Example: 未提供 slug 時操作失敗
      When 系統查詢字型集合 ""，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為有效值

    Example: 無效 context 時操作失敗
      Given 系統中已註冊字型集合 "google-fonts"，name "Google Fonts"
      When 系統查詢字型集合 "google-fonts"，requesterId "Alice"，requesterRole "ADMINISTRATOR"，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳字型集合的完整欄位

    Example: 回傳完整字型集合資訊
      Given 系統中已註冊字型集合 "google-fonts"，name "Google Fonts"，description "Free fonts by Google"
      When 系統查詢字型集合 "google-fonts"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 slug 應為 "google-fonts"
      And 查詢結果的 name 應為 "Google Fonts"
      And 查詢結果的 description 應為 "Free fonts by Google"
      And 查詢結果應包含欄位 "font_families"
      And 查詢結果應包含欄位 "categories"

  Rule: 後置（狀態）- font_families 包含各字型的詳細設定

    Example: font_families 包含字型詳細資訊
      Given 系統中已註冊字型集合 "google-fonts"，name "Google Fonts"，包含以下字型家族：
        | name  | fontFamily | slug  | category   |
        | Roboto | Roboto    | roboto | sans-serif |
        | Lato   | Lato      | lato   | sans-serif |
      When 系統查詢字型集合 "google-fonts"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 font_families 應包含 2 筆記錄

  Rule: 後置（狀態）- categories 包含字型分類標籤

    Example: categories 包含分類標籤
      Given 系統中已註冊字型集合 "google-fonts"，name "Google Fonts"，包含以下分類：
        | slug       | name       |
        | sans-serif | Sans Serif |
        | serif      | Serif      |
      When 系統查詢字型集合 "google-fonts"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 categories 應包含 2 筆記錄
