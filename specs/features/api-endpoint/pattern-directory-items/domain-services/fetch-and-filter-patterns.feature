Feature: FetchAndFilterPatterns

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- category 為選填

    Example: 指定 category 時僅回傳該分類的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | categories |
        | PAT-001 | Hero Section   | banner     |
        | PAT-002 | Contact Form   | forms      |
      When 系統從外部目錄取得並篩選模式，category "banner"
      Then 操作成功
      And 查詢結果應包含 1 筆模式
      And 查詢結果的第 1 筆應為 "PAT-001"

  Rule: 前置（參數）- keyword 為選填

    Example: 指定 keyword 時僅回傳符合的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | keywords   |
        | PAT-001 | Hero Section   | hero       |
        | PAT-002 | Blog Layout    | blog       |
      When 系統從外部目錄取得並篩選模式，keyword "blog"
      Then 操作成功
      And 查詢結果應包含 1 筆模式
      And 查詢結果的第 1 筆應為 "PAT-002"

  Rule: 前置（參數）- slug 為選填

    Example: 指定 slug 時僅回傳符合的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | slug           |
        | PAT-001 | Hero Section   | hero-section   |
        | PAT-002 | Blog Layout    | blog-layout    |
      When 系統從外部目錄取得並篩選模式，slug "hero-section"
      Then 操作成功
      And 查詢結果應包含 1 筆模式
      And 查詢結果的第 1 筆應為 "PAT-001"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 指定 category 時結果僅包含該分類下的模式

    Example: 篩選特定分類的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | categories |
        | PAT-001 | Hero Section   | banner     |
        | PAT-002 | Contact Form   | forms      |
        | PAT-003 | Feature Banner | banner     |
      When 系統從外部目錄取得並篩選模式，category "banner"
      Then 操作成功
      And 查詢結果應包含 2 筆模式

  Rule: 後置（狀態）- 分類無符合結果時回傳空列表

    Example: 無匹配分類的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | categories |
        | PAT-001 | Hero Section   | banner     |
      When 系統從外部目錄取得並篩選模式，category "nonexistent"
      Then 操作成功
      And 查詢結果應為空列表

  Rule: 後置（狀態）- 關鍵字無符合結果時回傳空列表

    Example: 無匹配關鍵字的模式
      Given 外部佈景模式目錄有以下模式：
        | key     | title          | keywords |
        | PAT-001 | Hero Section   | hero     |
      When 系統從外部目錄取得並篩選模式，keyword "nonexistent"
      Then 操作成功
      And 查詢結果應為空列表

  Rule: 後置（狀態）- 外部目錄服務中無任何模式時回傳空列表

    Example: 外部目錄為空
      Given 外部佈景模式目錄無任何模式
      When 系統從外部目錄取得並篩選模式
      Then 操作成功
      And 查詢結果應為空列表

  Rule: 後置（狀態）- 查詢結果應使用快取機制

    Example: 快取命中時直接回傳快取結果
      Given 外部佈景模式目錄有以下模式：
        | key     | title        | categories |
        | PAT-001 | Hero Section | banner     |
      And 先前已查詢並快取了 category "banner" 的結果
      When 系統從外部目錄取得並篩選模式，category "banner"
      Then 操作成功
      And 查詢結果應來自快取
      And 不應發送外部請求

  Rule: 後置（狀態）- 每筆模式應回傳完整欄位

    Example: 模式回傳完整欄位
      Given 外部佈景模式目錄有以下模式：
        | key     | title        | categories | keywords | description      | viewport_width |
        | PAT-001 | Hero Section | banner     | hero     | A hero section   | 1200           |
      When 系統從外部目錄取得並篩選模式
      Then 操作成功
      And 查詢結果第 1 筆應包含 id
      And 查詢結果第 1 筆應包含 pattern_id
      And 查詢結果第 1 筆應包含 title
      And 查詢結果第 1 筆應包含 content
      And 查詢結果第 1 筆應包含 categories
      And 查詢結果第 1 筆應包含 keywords
      And 查詢結果第 1 筆應包含 description
      And 查詢結果第 1 筆應包含 viewport_width
      And 查詢結果第 1 筆應包含 block_types
