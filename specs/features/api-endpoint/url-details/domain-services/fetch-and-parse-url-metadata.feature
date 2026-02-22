Feature: FetchAndParseUrlMetadata

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- url 對應的遠端資源必須可存取

    Example: 遠端請求失敗時操作失敗
      Given 目標網址 "https://unreachable.example.com" 無法存取
      When 系統擷取並解析網址中繼資料，url "https://unreachable.example.com"
      Then 操作失敗
      And 錯誤訊息應為 "unable to retrieve url details"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 快取命中時應直接回傳快取結果

    Example: 快取命中時不發送遠端請求
      Given 網址 "https://example.com" 的中繼資料已快取，title "Example"，icon "https://example.com/favicon.ico"，description "An example"，image "https://example.com/og.png"
      When 系統擷取並解析網址中繼資料，url "https://example.com"
      Then 操作成功
      And 查詢結果的 title 應為 "Example"
      And 查詢結果的 icon 應為 "https://example.com/favicon.ico"
      And 查詢結果的 description 應為 "An example"
      And 查詢結果的 image 應為 "https://example.com/og.png"

  Rule: 後置（狀態）- 快取未命中時應從遠端擷取並解析中繼資料

    Example: 成功擷取完整中繼資料
      Given 目標網址 "https://blog.example.com" 回應 HTML，title "My Blog"，icon "https://blog.example.com/icon.png"，description "A great blog"，image "https://blog.example.com/cover.jpg"
      When 系統擷取並解析網址中繼資料，url "https://blog.example.com"
      Then 操作成功
      And 查詢結果的 title 應為 "My Blog"
      And 查詢結果的 icon 應為 "https://blog.example.com/icon.png"
      And 查詢結果的 description 應為 "A great blog"
      And 查詢結果的 image 應為 "https://blog.example.com/cover.jpg"

  Rule: 後置（狀態）- 目標網頁缺少某項中繼資料時對應欄位應為空字串

    Example: 目標網頁缺少 icon 與 image 時對應欄位為空字串
      Given 目標網址 "https://minimal.example.com" 回應 HTML，title "Minimal Page"，icon 缺失，description "Simple page"，image 缺失
      When 系統擷取並解析網址中繼資料，url "https://minimal.example.com"
      Then 操作成功
      And 查詢結果的 title 應為 "Minimal Page"
      And 查詢結果的 icon 應為 ""
      And 查詢結果的 description 應為 "Simple page"
      And 查詢結果的 image 應為 ""

  Rule: 後置（狀態）- 解析結果應寫入快取

    Example: 擷取成功後結果寫入快取
      Given 目標網址 "https://news.example.com" 回應 HTML，title "News"，icon ""，description "Latest news"，image "https://news.example.com/hero.jpg"
      When 系統擷取並解析網址中繼資料，url "https://news.example.com"
      Then 操作成功
      And 網址 "https://news.example.com" 的中繼資料快取應存在，有效期 1 小時
