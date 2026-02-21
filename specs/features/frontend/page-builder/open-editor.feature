@frontend
Feature: 開啟頁面編輯器
  作為編輯者
  我想要開啟頁面編輯器
  以便使用拖放方式編輯頁面內容

  # 參考:
  #   sitemap.yml → PageBuilderEditor (/pages/:id/edit)
  #   api.yml → GET /api/pages/{id}, GET /api/block-types

  Background:
    Given 用戶 "Alice" 已登入，角色為 "EDITOR"

  # ==========================================================
  # 編輯器載入
  # ==========================================================

  Rule: 前置（載入）- 編輯器載入時顯示區塊面板與畫布

    Example: 載入空白頁面的編輯器
      Given API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-001 | 測試頁面 | DRAFT  |             |
      And API 回傳以下區塊類型：
        | name           | title | category |
        | core/paragraph | 段落  | text     |
        | core/heading   | 標題  | text     |
        | core/image     | 圖片  | media    |
        | core/button    | 按鈕  | design   |
      When 用戶前往頁面 "PAGE-001" 的編輯器
      Then 頁面應顯示「區塊面板」
      And 區塊面板應包含分類 "text"
      And 區塊面板應包含分類 "media"
      And 區塊面板應包含分類 "design"
      And 頁面應顯示「畫布」
      And 畫布應為空白

    Example: 載入有內容的頁面
      Given API 回傳以下頁面：
        | id       | title    | status  | content_raw                                              |
        | PAGE-002 | 關於我們 | PUBLISH | <!-- wp:paragraph --><p>歡迎來到我們的網站</p><!-- /wp:paragraph --> |
      And API 回傳以下區塊類型：
        | name           | title | category |
        | core/paragraph | 段落  | text     |
      When 用戶前往頁面 "PAGE-002" 的編輯器
      Then 頁面應顯示「畫布」
      And 畫布中應包含 1 個區塊

  # ==========================================================
  # 區塊面板顯示
  # ==========================================================

  Rule: 後置（區塊面板）- 區塊面板依分類分組顯示區塊類型

    Example: 區塊面板顯示各分類下的區塊
      Given API 回傳以下區塊類型：
        | name           | title | category |
        | core/paragraph | 段落  | text     |
        | core/heading   | 標題  | text     |
        | core/image     | 圖片  | media    |
        | core/button    | 按鈕  | design   |
      And API 回傳以下頁面：
        | id       | title    | status | content_raw |
        | PAGE-003 | 空白頁面 | DRAFT  |             |
      When 用戶前往頁面 "PAGE-003" 的編輯器
      Then "text" 分類下應包含區塊 "段落"
      And "text" 分類下應包含區塊 "標題"
      And "media" 分類下應包含區塊 "圖片"
      And "design" 分類下應包含區塊 "按鈕"

  # ==========================================================
  # 認證需求
  # ==========================================================

  Rule: 前置（認證）- 未認證用戶無法進入編輯器

    Example: 未認證用戶被導向登入頁面
      Given 用戶未登入
      When 用戶前往頁面 "PAGE-001" 的編輯器
      Then 頁面應導向登入頁面

  # ==========================================================
  # 頁面不存在
  # ==========================================================

  Rule: 後置（錯誤）- 頁面不存在時顯示錯誤

    Example: 編輯不存在的頁面
      Given API 回傳頁面 "PAGE-999" 不存在
      And API 回傳以下區塊類型：
        | name           | title | category |
        | core/paragraph | 段落  | text     |
      When 用戶前往頁面 "PAGE-999" 的編輯器
      Then 頁面應顯示 "頁面不存在"
