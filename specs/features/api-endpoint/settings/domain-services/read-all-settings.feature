Feature: ReadAllSettings

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- requester_id 與 requester_role 為必要輸入

    Example: 已認證 Administrator 可讀取所有設定
      When 系統讀取所有設定，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳所有已註冊的設定項目

    Example: 回傳完整設定物件
      Given 系統中有以下網站設定：
        | key                    | value              |
        | title                  | My WordPress Site  |
        | description            | Just another site  |
        | url                    | http://example.com |
        | email                  | admin@example.com  |
        | timezone               | Asia/Taipei        |
        | date_format            | Y-m-d              |
        | time_format            | H:i                |
        | start_of_week          | 1                  |
        | language               | zh_TW              |
        | use_smilies            | true               |
        | default_category       | 1                  |
        | default_post_format    | standard           |
        | posts_per_page         | 10                 |
        | show_on_front          | posts              |
        | page_on_front          | 0                  |
        | page_for_posts         | 0                  |
        | default_ping_status    | open               |
        | default_comment_status | open               |
        | site_logo              | 0                  |
        | site_icon              | 0                  |
      When 系統讀取所有設定，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 title 應為 "My WordPress Site"
      And 查詢結果的 description 應為 "Just another site"
      And 查詢結果的 url 應為 "http://example.com"
      And 查詢結果的 email 應為 "admin@example.com"
      And 查詢結果的 timezone 應為 "Asia/Taipei"
      And 查詢結果的 date_format 應為 "Y-m-d"
      And 查詢結果的 time_format 應為 "H:i"
      And 查詢結果的 start_of_week 應為 1
      And 查詢結果的 language 應為 "zh_TW"
      And 查詢結果的 use_smilies 應為 true
      And 查詢結果的 default_category 應為 1
      And 查詢結果的 default_post_format 應為 "standard"
      And 查詢結果的 posts_per_page 應為 10
      And 查詢結果的 show_on_front 應為 "posts"
      And 查詢結果的 page_on_front 應為 0
      And 查詢結果的 page_for_posts 應為 0
      And 查詢結果的 default_ping_status 應為 "open"
      And 查詢結果的 default_comment_status 應為 "open"
      And 查詢結果的 site_logo 應為 0
      And 查詢結果的 site_icon 應為 0
