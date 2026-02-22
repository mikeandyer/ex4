Feature: ApplyTemplateUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 範本必須存在

    Example: 範本不存在時操作失敗
      When 系統對範本 "mytheme//nonexistent" 執行更新，title "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- 所有欄位皆為可選

    Example: 不提供任何更新欄位時仍可執行
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，title "Index"
      When 系統對範本 "mytheme//index" 執行更新
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新

    Example: 僅更新 title 時其他欄位保持原值
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，title "Index"，content "original content"
      When 系統對範本 "mytheme//index" 執行更新，title "Updated Index"
      Then 操作成功
      And 範本 "mytheme//index" 的 title 應為 "Updated Index"
      And 範本 "mytheme//index" 的 content 應為 "original content"

  Rule: 後置（狀態）- 若提供 title 則範本標題更新為新值

    Example: 更新 title
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，title "Index"
      When 系統對範本 "mytheme//index" 執行更新，title "New Index Title"
      Then 操作成功
      And 範本 "mytheme//index" 的 title 應為 "New Index Title"

  Rule: 後置（狀態）- 若提供 content 則範本內容更新為新值

    Example: 更新 content
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，content "old content"
      When 系統對範本 "mytheme//index" 執行更新，content "<!-- wp:heading --><h2>New</h2><!-- /wp:heading -->"
      Then 操作成功
      And 範本 "mytheme//index" 的 content 應為 "<!-- wp:heading --><h2>New</h2><!-- /wp:heading -->"

  Rule: 後置（狀態）- 若提供 description 則範本描述更新為新值

    Example: 更新 description
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，description "old desc"
      When 系統對範本 "mytheme//index" 執行更新，description "Updated description"
      Then 操作成功
      And 範本 "mytheme//index" 的 description 應為 "Updated description"

  Rule: 後置（狀態）- 若提供 status 則範本狀態更新為新值

    Example: 更新 status 為 draft
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，status "publish"
      When 系統對範本 "mytheme//index" 執行更新，status "draft"
      Then 操作成功
      And 範本 "mytheme//index" 的 status 應為 "draft"

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 更新後 modified 時間戳更新
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，modified "2025-01-01T00:00:00"
      When 系統對範本 "mytheme//index" 執行更新，title "Updated"
      Then 操作成功
      And 範本 "mytheme//index" 的 modified 應晚於 "2025-01-01T00:00:00"

  Rule: 後置（狀態）- 主題檔案範本首次更新時自動建立資料庫副本

    Example: 主題範本更新後 source 變為 custom
      Given 系統中有主題檔案範本 "mytheme//index"，source "theme"
      When 系統對範本 "mytheme//index" 執行更新，title "Custom Index"
      Then 操作成功
      And 範本 "mytheme//index" 的 source 應為 "custom"
      And 範本 "mytheme//index" 的 title 應為 "Custom Index"
