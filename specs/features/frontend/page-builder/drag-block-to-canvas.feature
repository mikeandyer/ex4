@frontend
Feature: 拖放區塊到畫布
  作為編輯者
  我想要從區塊面板拖放區塊到畫布
  以便在頁面中新增內容區塊

  # 參考:
  #   sitemap.yml → PageBuilderEditor (/pages/:id/edit)
  #   api.yml → GET /api/pages/{id}, GET /api/block-types

  Background:
    Given 用戶 "Alice" 已登入，角色為 "EDITOR"
    And API 回傳以下區塊類型：
      | name           | title | category |
      | core/paragraph | 段落  | text     |
      | core/heading   | 標題  | text     |
      | core/image     | 圖片  | media    |
      | core/button    | 按鈕  | design   |

  # ==========================================================
  # 基本拖放
  # ==========================================================

  Rule: 後置（拖放）- 拖放區塊到空白畫布，區塊出現在畫布中

    Example: 拖放段落區塊到空白畫布
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-001 | 測試頁面 | DRAFT  |             |
      And 用戶已開啟頁面 "PAGE-001" 的編輯器
      When 用戶將 "段落" 區塊拖放到畫布
      Then 畫布中應包含 1 個區塊
      And 畫布中第 1 個區塊的類型應為 "paragraph"

    Example: 拖放標題區塊到空白畫布
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-002 | 測試頁面 | DRAFT  |             |
      And 用戶已開啟頁面 "PAGE-002" 的編輯器
      When 用戶將 "標題" 區塊拖放到畫布
      Then 畫布中應包含 1 個區塊
      And 畫布中第 1 個區塊的類型應為 "heading"

    Example: 拖放圖片區塊到空白畫布
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-003 | 測試頁面 | DRAFT  |             |
      And 用戶已開啟頁面 "PAGE-003" 的編輯器
      When 用戶將 "圖片" 區塊拖放到畫布
      Then 畫布中應包含 1 個區塊
      And 畫布中第 1 個區塊的類型應為 "image"

  # ==========================================================
  # 連續拖放
  # ==========================================================

  Rule: 後置（連續拖放）- 連續拖放多個區塊，依序出現在畫布中

    Example: 連續拖放兩個區塊
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-004 | 測試頁面 | DRAFT  |             |
      And 用戶已開啟頁面 "PAGE-004" 的編輯器
      When 用戶將 "標題" 區塊拖放到畫布
      And 用戶將 "段落" 區塊拖放到畫布
      Then 畫布中應包含 2 個區塊
      And 畫布中第 1 個區塊的類型應為 "heading"
      And 畫布中第 2 個區塊的類型應為 "paragraph"

    Example: 連續拖放三種不同類型的區塊
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-005 | 測試頁面 | DRAFT  |             |
      And 用戶已開啟頁面 "PAGE-005" 的編輯器
      When 用戶將 "標題" 區塊拖放到畫布
      And 用戶將 "段落" 區塊拖放到畫布
      And 用戶將 "圖片" 區塊拖放到畫布
      Then 畫布中應包含 3 個區塊
      And 畫布中第 1 個區塊的類型應為 "heading"
      And 畫布中第 2 個區塊的類型應為 "paragraph"
      And 畫布中第 3 個區塊的類型應為 "image"

  # ==========================================================
  # 拖放到已有內容的畫布
  # ==========================================================

  Rule: 後置（追加）- 拖放區塊到已有內容的畫布，新區塊追加在最後

    Example: 已有一個段落，再拖放一個標題
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw                                              |
        | PAGE-006 | 測試頁面 | DRAFT  | <!-- wp:paragraph --><p>既有內容</p><!-- /wp:paragraph --> |
      And 用戶已開啟頁面 "PAGE-006" 的編輯器
      And 畫布中應包含 1 個區塊
      When 用戶將 "標題" 區塊拖放到畫布
      Then 畫布中應包含 2 個區塊
      And 畫布中第 2 個區塊的類型應為 "heading"
