Feature: ExecuteSearch

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- search 必須為已驗證的搜尋關鍵字

    Example: 無匹配結果時回傳空陣列
      Given 系統中有文章 "POST-001"，status "publish"，title "WordPress Guide"
      When 系統執行搜尋，search "nonexistent"，type "post"
      Then 操作成功
      And 查詢結果應為空陣列

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- type 為 post 時僅搜尋已發布的文章與頁面

    Example: 搜尋已發布文章
      Given 系統中有文章 "POST-001"，status "publish"，title "WordPress Guide"
      And 系統中有文章 "POST-002"，status "draft"，title "WordPress Draft"
      When 系統執行搜尋，search "WordPress"，type "post"
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id       | type | subtype |
        | POST-001 | post | post    |

  Rule: 後置（狀態）- type 為 term 時僅搜尋公開的分類與標籤

    Example: 搜尋分類與標籤
      Given 系統中有分類 "CAT-001"，name "WordPress Tips"
      And 系統中有標籤 "TAG-001"，name "WordPress"
      When 系統執行搜尋，search "WordPress"，type "term"
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id      | type | subtype  |
        | CAT-001 | term | category |
        | TAG-001 | term | post_tag |

  Rule: 後置（狀態）- type 為 post-format 時搜尋文章格式

    Example: 搜尋文章格式
      Given 系統中有文章格式 "FORMAT-001"，name "Gallery"
      When 系統執行搜尋，search "Gallery"，type "post-format"
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id         | type        |
        | FORMAT-001 | post-format |

  Rule: 後置（狀態）- subtype 為特定值時僅搜尋該子類型

    Example: subtype 為 page 時僅搜尋頁面
      Given 系統中有文章 "POST-001"，status "publish"，title "WordPress Guide"
      And 系統中有頁面 "PAGE-001"，status "publish"，title "WordPress About"
      When 系統執行搜尋，search "WordPress"，type "post"，subtype "page"
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id       | type | subtype |
        | PAGE-001 | post | page    |

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的項目

    Example: include 篩選僅回傳指定 ID
      Given 系統中有文章 "POST-001"，status "publish"，title "WordPress Guide"
      And 系統中有文章 "POST-002"，status "publish"，title "WordPress Tutorial"
      When 系統執行搜尋，search "WordPress"，type "post"，include ["POST-001"]
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id       | type | subtype |
        | POST-001 | post | post    |

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的項目

    Example: exclude 篩選排除指定 ID
      Given 系統中有文章 "POST-001"，status "publish"，title "WordPress Guide"
      And 系統中有文章 "POST-002"，status "publish"，title "WordPress Tutorial"
      When 系統執行搜尋，search "WordPress"，type "post"，exclude ["POST-001"]
      Then 操作成功
      And 查詢結果應包含以下項目：
        | id       | type | subtype |
        | POST-002 | post | post    |

  Rule: 後置（狀態）- 搜尋結果絕不包含非公開狀態的內容

    Example: draft 狀態文章不出現在搜尋結果中
      Given 系統中有文章 "POST-001"，status "draft"，title "WordPress Draft"
      And 系統中有文章 "POST-002"，status "private"，title "WordPress Private"
      And 系統中有文章 "POST-003"，status "trash"，title "WordPress Trash"
      When 系統執行搜尋，search "WordPress"，type "post"
      Then 操作成功
      And 查詢結果應為空陣列
