Feature: ApplyMediaPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統對 Media "MEDIA-NONEXISTENT" 執行部分更新，title "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- 至少需提供一個更新欄位

    Example: 未提供任何更新欄位時操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 執行部分更新，未提供任何欄位
      Then 操作失敗
      And 錯誤訊息應為 "no fields to update"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- title 若提供應更新為新值

    Example: 更新 title 成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，title "Old Title"
      When 系統對 Media "MEDIA-001" 執行部分更新，title "New Title"
      Then 操作成功
      And Media "MEDIA-001" 的 title 應為 "New Title"

  Rule: 後置（狀態）- altText 若提供應更新為新值

    Example: 更新 altText 成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，altText "Old alt"
      When 系統對 Media "MEDIA-001" 執行部分更新，altText "New alt text"
      Then 操作成功
      And Media "MEDIA-001" 的 alt_text 應為 "New alt text"

    Example: 空字串可清除 altText
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，altText "Some alt"
      When 系統對 Media "MEDIA-001" 執行部分更新，altText ""
      Then 操作成功
      And Media "MEDIA-001" 的 alt_text 應為 ""

  Rule: 後置（狀態）- caption 若提供應更新為新值

    Example: 更新 caption 成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 執行部分更新，caption "New caption"
      Then 操作成功
      And Media "MEDIA-001" 的 caption 應為 "New caption"

  Rule: 後置（狀態）- post 若提供則將媒體附加到指定文章

    Example: 設定 post 將媒體附加到文章
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，post 0
      When 系統對 Media "MEDIA-001" 執行部分更新，post "POST-001"
      Then 操作成功
      And Media "MEDIA-001" 的 post 應為 "POST-001"

    Example: 設定 post 為 0 將媒體從文章分離
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，post "POST-001"
      When 系統對 Media "MEDIA-001" 執行部分更新，post 0
      Then 操作成功
      And Media "MEDIA-001" 的 post 應為 0

  Rule: 後置（狀態）- commentStatus 若提供應更新為新值

    Example: 更新 commentStatus 成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，commentStatus "open"
      When 系統對 Media "MEDIA-001" 執行部分更新，commentStatus "closed"
      Then 操作成功
      And Media "MEDIA-001" 的 comment_status 應為 "closed"

  Rule: 後置（狀態）- 未提供的欄位保持原值

    Example: 僅更新 title 時其他欄位保持不變
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，title "Old Title"，altText "Original alt"
      When 系統對 Media "MEDIA-001" 執行部分更新，title "New Title"
      Then 操作成功
      And Media "MEDIA-001" 的 title 應為 "New Title"
      And Media "MEDIA-001" 的 alt_text 應為 "Original alt"

  Rule: 後置（狀態）- modified 與 modifiedGmt 自動更新為當前時間

    Example: 更新後 modified 時間自動更新
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 執行部分更新，title "Updated Title"
      Then 操作成功
      And Media "MEDIA-001" 的 modified 不為空
      And Media "MEDIA-001" 的 modified_gmt 不為空
