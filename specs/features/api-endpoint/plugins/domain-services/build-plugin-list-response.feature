Feature: BuildPluginListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- status 若提供必須為 active 或 inactive

    Example: 無效的 status 篩選值操作失敗
      When 系統查詢外掛列表，status "unknown"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      When 系統查詢外掛列表，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 無已安裝外掛時應回傳空陣列

    Example: 系統無外掛時回傳空列表
      When 系統查詢外掛列表
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 指定 status 時結果應僅包含該狀態的外掛

    Example: 篩選 active 狀態的外掛
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      And 系統中有外掛 "PLG-002"，plugin "hello-dolly/hello"，name "Hello Dolly"，status "inactive"
      When 系統查詢外掛列表，status "active"
      Then 操作成功
      And 查詢結果應有 1 筆
      And 查詢結果第 1 筆的 plugin 應為 "akismet/akismet"

  Rule: 後置（狀態）- 指定 search 時應依關鍵字搜尋外掛名稱

    Example: 以關鍵字搜尋外掛
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      And 系統中有外掛 "PLG-002"，plugin "hello-dolly/hello"，name "Hello Dolly"，status "active"
      When 系統查詢外掛列表，search "Akismet"
      Then 操作成功
      And 查詢結果應有 1 筆
      And 查詢結果第 1 筆的 name 應為 "Akismet"

  Rule: 後置（狀態）- view context 應回傳基本欄位

    Example: view context 回傳外掛基本資訊
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"，version "5.0"
      When 系統查詢外掛列表，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 plugin 應為 "akismet/akismet"
      And 查詢結果第 1 筆的 name 應為 "Akismet"
      And 查詢結果第 1 筆的 status 應為 "active"
      And 查詢結果第 1 筆的 version 應為 "5.0"

  Rule: 後置（狀態）- edit context 應回傳所有欄位含 description raw

    Example: edit context 回傳含 raw 的完整資訊
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統查詢外掛列表，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含 description raw 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳 plugin、status、name
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統查詢外掛列表，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆的 plugin 應為 "akismet/akismet"
      And 查詢結果第 1 筆的 status 應為 "active"
      And 查詢結果第 1 筆的 name 應為 "Akismet"
      And 查詢結果第 1 筆不應包含 version 欄位
