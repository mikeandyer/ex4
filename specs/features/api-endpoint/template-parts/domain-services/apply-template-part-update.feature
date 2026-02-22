Feature: ApplyTemplatePartUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 模板組件必須存在

    Example: 模板組件不存在時操作失敗
      When 系統對模板組件 "mytheme//nonexistent" 執行更新，title "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- 所有欄位皆為可選

    Example: 不提供任何更新欄位時仍可執行
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新

    Example: 僅更新 title 時其他欄位保持原值
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，content "original content"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新，title "Updated Header"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 title 應為 "Updated Header"
      And 模板組件 "mytheme//header" 的 content 應為 "original content"

  Rule: 後置（狀態）- 若提供 title 則模板組件標題更新為新值

    Example: 更新 title
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，title "Header"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新，title "New Header Title"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 title 應為 "New Header Title"

  Rule: 後置（狀態）- 若提供 content 則模板組件內容更新為新值

    Example: 更新 content
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，content "old content"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新，content "<!-- wp:heading --><h2>New</h2><!-- /wp:heading -->"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 content 應為 "<!-- wp:heading --><h2>New</h2><!-- /wp:heading -->"

  Rule: 後置（狀態）- 若提供 status 則模板組件狀態更新為新值

    Example: 更新 status 為 draft
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，status "publish"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新，status "draft"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 status 應為 "draft"

  Rule: 後置（狀態）- 若提供 area 則模板組件區域歸屬更新為新值

    Example: 更新 area
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，area "header"
      When 系統對模板組件 "mytheme//header" 執行更新，area "sidebar"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 area 應為 "sidebar"

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 更新後 modified 時間戳更新
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，area "header"，modified "2025-01-01T00:00:00"
      When 系統對模板組件 "mytheme//header" 執行更新，title "Updated"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 modified 應晚於 "2025-01-01T00:00:00"

  Rule: 後置（狀態）- 主題檔案模板組件首次更新時自動建立資料庫副本

    Example: 主題模板組件更新後 source 變為 custom
      Given 系統中有主題檔案模板組件 "mytheme//header"，area "header"，source "theme"
      When 系統對模板組件 "mytheme//header" 執行更新，title "Custom Header"
      Then 操作成功
      And 模板組件 "mytheme//header" 的 source 應為 "custom"
      And 模板組件 "mytheme//header" 的 title 應為 "Custom Header"
