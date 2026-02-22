Feature: QueryExternalBlockDirectory

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統查詢外部區塊目錄，term <term>，page <page>，per_page <per_page>
      Then 操作失敗

      Examples:
        | 缺少參數 | term      | page | per_page |
        | term     |           | 1    | 10       |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 依 term 搜尋外部區塊目錄應回傳符合條件的區塊外掛清單

    Example: 搜尋關鍵字有匹配結果時回傳區塊外掛清單
      Given 外部區塊目錄中有以下區塊外掛：
        | name                        | title           | id              | rating | active_installs |
        | starter-developer/gallery   | Gallery Starter | gallery-starter | 90     | 5000            |
        | starter-developer/gallery-2 | Gallery Plus    | gallery-plus    | 80     | 3000            |
      When 系統查詢外部區塊目錄，term "gallery"，page 1，per_page 10
      Then 操作成功
      And 查詢結果應包含 2 筆區塊目錄項目
      And 查詢結果第 1 筆的 name 應為 "starter-developer/gallery"
      And 查詢結果第 1 筆的 title 應為 "Gallery Starter"
      And 查詢結果第 1 筆的 id 應為 "gallery-starter"

  Rule: 後置（狀態）- 每筆結果應映射為 BlockDirectoryItem 包含完整欄位

    Example: 回傳結果包含所有必要欄位
      Given 外部區塊目錄中有以下區塊外掛：
        | name                      | title           | description       | id              | rating | rating_count | active_installs | author_block_rating | author_block_count | author      | icon                          | last_updated             | humanized_updated |
        | starter-developer/gallery | Gallery Starter | A gallery plugin. | gallery-starter | 90     | 150          | 5000            | 88                  | 3                  | StarterDev  | https://example.com/icon.png  | 2025-01-15T10:00:00.000Z | 1 month ago       |
      When 系統查詢外部區塊目錄，term "gallery"，page 1，per_page 10
      Then 操作成功
      And 查詢結果第 1 筆的 name 應為 "starter-developer/gallery"
      And 查詢結果第 1 筆的 title 應為 "Gallery Starter"
      And 查詢結果第 1 筆的 description 應為 "A gallery plugin."
      And 查詢結果第 1 筆的 id 應為 "gallery-starter"
      And 查詢結果第 1 筆的 rating 應為 90
      And 查詢結果第 1 筆的 rating_count 應為 150
      And 查詢結果第 1 筆的 active_installs 應為 5000
      And 查詢結果第 1 筆的 author_block_rating 應為 88
      And 查詢結果第 1 筆的 author_block_count 應為 3
      And 查詢結果第 1 筆的 author 應為 "StarterDev"
      And 查詢結果第 1 筆的 icon 應為 "https://example.com/icon.png"
      And 查詢結果第 1 筆的 last_updated 應為 "2025-01-15T10:00:00.000Z"
      And 查詢結果第 1 筆的 humanized_updated 應為 "1 month ago"

  Rule: 後置（狀態）- 支援分頁且回應包含 total 與 total_pages

    Example: 分頁回傳正確的 total 與 total_pages
      Given 外部區塊目錄中有 25 筆符合 "gallery" 的區塊外掛
      When 系統查詢外部區塊目錄，term "gallery"，page 1，per_page 10
      Then 操作成功
      And 查詢結果應包含 10 筆區塊目錄項目
      And 查詢結果 total 應為 25
      And 查詢結果 total_pages 應為 3

  Rule: 後置（狀態）- 無符合結果時回傳空陣列

    Example: 搜尋無匹配結果時回傳空陣列
      Given 外部區塊目錄中無符合 "nonexistent-plugin-xyz" 的區塊外掛
      When 系統查詢外部區塊目錄，term "nonexistent-plugin-xyz"，page 1，per_page 10
      Then 操作成功
      And 查詢結果應包含 0 筆區塊目錄項目
      And 查詢結果 total 應為 0

  Rule: 後置（狀態）- 超出頁碼範圍時回傳空陣列

    Example: 頁碼超出範圍時回傳空陣列
      Given 外部區塊目錄中有 5 筆符合 "gallery" 的區塊外掛
      When 系統查詢外部區塊目錄，term "gallery"，page 10，per_page 10
      Then 操作成功
      And 查詢結果應包含 0 筆區塊目錄項目
