Feature: BuildFontFamilyListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- orderby 僅支援 id 或 include

    Example: 不支援的 orderby 值操作失敗
      When 系統查詢字型家族列表，orderby "title"，order "asc"
      Then 操作失敗
      And 錯誤訊息應為 "invalid orderby parameter"

  Rule: 前置（參數）- order 限 asc 或 desc

    Example: 不支援的 order 值操作失敗
      When 系統查詢字型家族列表，orderby "id"，order "random"
      Then 操作失敗
      And 錯誤訊息應為 "invalid order parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 若無字型家族應回傳空陣列

    Example: 系統中無字型家族時回傳空陣列
      When 系統查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 0 筆字型家族

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 未指定分頁參數時使用預設值
      Given 系統中有 15 個字型家族
      When 系統查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 10 筆字型家族
      And 查詢結果的總筆數應為 15
      And 查詢結果的總頁數應為 2

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的字型家族

    Example: 使用 include 篩選特定字型家族
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 系統中有字型家族 "FF-003"，name "Lato"，slug "lato"
      When 系統查詢字型家族列表，include ["FF-001", "FF-003"]
      Then 操作成功
      And 查詢結果應包含 2 筆字型家族
      And 查詢結果應包含 FontFamily "FF-001"
      And 查詢結果應包含 FontFamily "FF-003"
      And 查詢結果不應包含 FontFamily "FF-002"

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的字型家族

    Example: 使用 exclude 排除特定字型家族
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 系統中有字型家族 "FF-003"，name "Lato"，slug "lato"
      When 系統查詢字型家族列表，exclude ["FF-002"]
      Then 操作成功
      And 查詢結果應包含 2 筆字型家族
      And 查詢結果不應包含 FontFamily "FF-002"

  Rule: 後置（狀態）- orderby 為 include 時結果依 include 陣列順序排列

    Example: orderby include 時依指定順序排列
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 系統中有字型家族 "FF-003"，name "Lato"，slug "lato"
      When 系統查詢字型家族列表，include ["FF-003", "FF-001", "FF-002"]，orderby "include"
      Then 操作成功
      And 查詢結果第 1 筆應為 FontFamily "FF-003"
      And 查詢結果第 2 筆應為 FontFamily "FF-001"
      And 查詢結果第 3 筆應為 FontFamily "FF-002"

  Rule: 後置（狀態）- 每個字型家族包含 fontFaces 子字型面列表

    Example: 列表中每個字型家族包含其子字型面
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 1 筆字型家族
      And 查詢結果第 1 筆的 font_faces 應包含 1 筆字型面
