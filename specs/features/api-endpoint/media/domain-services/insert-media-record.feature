Feature: InsertMediaRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- file 為必填

    Example: 未提供 file 時操作失敗
      When 系統對 Media 建立記錄，file 未提供，requesterId "Alice"
      Then 操作失敗
      And 錯誤訊息應為 "file is required"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 由系統自動產生

    Example: 新建媒體記錄具有系統自動產生的 id
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 id 不為空

  Rule: 後置（狀態）- type 固定為 attachment

    Example: 新建媒體的 type 為 attachment
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 type 應為 "attachment"

  Rule: 後置（狀態）- status 固定為 inherit

    Example: 新建媒體的 status 為 inherit
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 status 應為 "inherit"

  Rule: 後置（狀態）- author 未指定時預設為請求者

    Example: 未指定 author 時預設為請求者
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 author 應為 "Alice"

  Rule: 後置（狀態）- title 未提供時自動從檔案名稱填入

    Example: 未提供 title 時從檔案名稱自動生成
      When 系統對 Media 建立記錄，file "my-vacation-photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 title 應為 "my-vacation-photo"

  Rule: 後置（狀態）- altText 若提供則儲存為中繼資料

    Example: 提供 altText 時正確儲存
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"，altText "A beautiful sunset"
      Then 操作成功
      And Media "MEDIA-NEW" 的 alt_text 應為 "A beautiful sunset"

  Rule: 後置（狀態）- post 若提供則將媒體附加到指定文章

    Example: 指定附加文章時正確關聯
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"，post "POST-001"
      Then 操作成功
      And Media "MEDIA-NEW" 的 post 應為 "POST-001"

  Rule: 後置（狀態）- sourceUrl 設為上傳檔案的完整 URL

    Example: sourceUrl 正確設定
      When 系統對 Media 建立記錄，file "photo.jpg"，requesterId "Alice"
      Then 操作成功
      And Media "MEDIA-NEW" 的 source_url 不為空
