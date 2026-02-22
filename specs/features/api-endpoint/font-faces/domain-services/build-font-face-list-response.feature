Feature: BuildFontFaceListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- orderby 僅支援 id 或 include

    Example: 不支援的 orderby 值操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統查詢字型家族 "FF-001" 的字型面列表，orderby "title"，order "asc"
      Then 操作失敗
      And 錯誤訊息應為 "invalid orderby parameter"

  Rule: 前置（參數）- order 限 asc 或 desc

    Example: 不支援的 order 值操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統查詢字型家族 "FF-001" 的字型面列表，orderby "id"，order "random"
      Then 操作失敗
      And 錯誤訊息應為 "invalid order parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 僅回傳屬於指定父字型家族的字型面

    Example: 不同字型家族的字型面互不影響
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      And 字型家族 "FF-002" 下有字型面 "FACE-002"，fontFamily "Roboto" src "https://example.com/roboto.woff2"
      When 系統查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 1 筆字型面
      And 查詢結果應包含 FontFace "FACE-001"
      And 查詢結果不應包含 FontFace "FACE-002"

  Rule: 後置（狀態）- 若無字型面應回傳空陣列

    Example: 字型家族下無字型面時回傳空陣列
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 0 筆字型面

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 未指定分頁參數時使用預設值
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有 15 個字型面
      When 系統查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 10 筆字型面
      And 查詢結果的總筆數應為 15
      And 查詢結果的總頁數應為 2

  Rule: 後置（狀態）- 回應包含符合條件的字型面總筆數與總頁數

    Example: 指定 per_page 為 5 時計算正確的總頁數
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有 12 個字型面
      When 系統查詢字型家族 "FF-001" 的字型面列表，per_page 5，page 1
      Then 操作成功
      And 查詢結果應包含 5 筆字型面
      And 查詢結果的總筆數應為 12
      And 查詢結果的總頁數應為 3
