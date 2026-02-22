Feature: InsertPostRecord

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- post_type 應固定為 post

    Example: 建立文章後 type 應為 post
      When 系統建立文章記錄，title "Type Post"，author "Alice"
      Then 操作成功
      And 文章的 type 應為 "post"

  Rule: 後置（狀態）- status 未指定時應預設為 draft

    Example: 未指定 status 時預設為 draft
      When 系統建立文章記錄，title "Draft Post"，author "Alice"
      Then 操作成功
      And 文章的 status 應為 "draft"

  Rule: 後置（狀態）- comment_status 未指定時應預設為 open

    Example: 未指定 comment_status 時預設為 open
      When 系統建立文章記錄，title "Comment Post"，author "Alice"
      Then 操作成功
      And 文章的 comment_status 應為 "open"

  Rule: 後置（狀態）- ping_status 未指定時應預設為 open

    Example: 未指定 ping_status 時預設為 open
      When 系統建立文章記錄，title "Ping Post"，author "Alice"
      Then 操作成功
      And 文章的 ping_status 應為 "open"

  Rule: 後置（狀態）- author 未指定時應預設為當前用戶

    Example: 未指定 author 時預設為 requesterId
      When 系統建立文章記錄，title "Author Post"，requesterId "Alice"
      Then 操作成功
      And 文章的 author 應為用戶 "Alice" 的 ID

  Rule: 後置（狀態）- sticky 為 true 時文章應被設為置頂

    Example: 指定 sticky 時文章應為置頂
      When 系統建立文章記錄，title "Sticky Post"，author "Bob"，sticky true
      Then 操作成功
      And 文章的 sticky 應為 true

  Rule: 後置（狀態）- 指定 format 時文章格式應設為指定值

    Example: 指定 format 時文章格式應正確
      When 系統建立文章記錄，title "Gallery Post"，author "Alice"，format "gallery"
      Then 操作成功
      And 文章的 format 應為 "gallery"

  Rule: 後置（狀態）- 指定 password 時 content.protected 應為 true

    Example: 密碼保護文章 content.protected 應為 true
      When 系統建立文章記錄，title "Protected Post"，author "Alice"，password "secret123"
      Then 操作成功
      And 文章的 content 的 protected 應為 true

  Rule: 後置（狀態）- 指定 date 與 status future 時應記錄排程日期

    Example: 排程文章應記錄 date
      When 系統建立文章記錄，title "Future Post"，author "Alice"，status "future"，date "2099-12-31T00:00:00"
      Then 操作成功
      And 文章的 status 應為 "future"
      And 文章的 date 應已設定
