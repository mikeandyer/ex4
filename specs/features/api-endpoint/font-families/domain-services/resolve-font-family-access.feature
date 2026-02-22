Feature: ResolveFontFamilyAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- fontFamilyId 對應的字型家族必須存在

    Example: 字型家族不存在時操作失敗
      When 系統查詢字型家族 "FF-NONEXISTENT" 的存取權限，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 不支援的 context 值操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統查詢字型家族 "FF-001" 的存取權限，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳欄位包含 id、themeJsonVersion、fontFaces、fontFamilySettings

    Example: 字型家族存在時回傳完整資料
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統查詢字型家族 "FF-001" 的存取權限，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "FF-001"
      And 查詢結果的 fontFamilySettings.name 應為 "Open Sans"
      And 查詢結果的 fontFamilySettings.slug 應為 "open-sans"
      And 查詢結果的 fontFamilySettings.fontFamily 應為 "'Open Sans', sans-serif"

  Rule: 後置（狀態）- fontFaces 為該字型家族下所有子字型面的列表

    Example: 字型家族有子字型面時 fontFaces 包含字型面
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans-normal.woff2" fontWeight "400"
      And 字型家族 "FF-001" 下有字型面 "FACE-002"，fontFamily "Open Sans" src "https://example.com/open-sans-bold.woff2" fontWeight "700"
      When 系統查詢字型家族 "FF-001" 的存取權限，context "view"
      Then 操作成功
      And 查詢結果的 font_faces 應包含 2 筆字型面

  Rule: 後置（狀態）- 若無子字型面則 fontFaces 為空陣列

    Example: 無子字型面時 fontFaces 為空陣列
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統查詢字型家族 "FF-001" 的存取權限，context "view"
      Then 操作成功
      And 查詢結果的 font_faces 應為空陣列
