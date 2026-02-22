Feature: InsertTemplateRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統當前啟用佈景主題為 "mytheme"

  # ========== 前置條件 ==========

  Rule: 前置（參數）- slug 為建立範本的核心參數

    Example: 提供最少必要參數建立範本
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 id 應為 "mytheme//custom-page"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- id 格式為 {theme}//{slug}

    Example: 範本 id 格式正確
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 id 應為 "mytheme//custom-page"

  Rule: 後置（狀態）- type 固定為 wp_template

    Example: 範本 type 為 wp_template
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 type 應為 "wp_template"

  Rule: 後置（狀態）- source 設為 custom

    Example: 新建範本 source 為 custom
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 source 應為 "custom"

  Rule: 後置（狀態）- is_custom 設為 true

    Example: 新建範本 is_custom 為 true
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 is_custom 應為 true

  Rule: 後置（狀態）- has_theme_file 設為 false

    Example: 新建範本 has_theme_file 為 false
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 has_theme_file 應為 false

  Rule: 後置（狀態）- status 未指定時預設為 publish

    Example: 未指定 status 時預設為 publish
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 status 應為 "publish"

    Example: 指定 status 為 draft 時應為 draft
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"，status "draft"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 status 應為 "draft"

  Rule: 後置（狀態）- author 設為 requester_id

    Example: 範本 author 為建立者
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 author 應為 "Alice"

  Rule: 後置（狀態）- content 未指定時為空

    Example: 未提供 content 時為空
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 content 應為空

  Rule: 後置（狀態）- title 未指定時為空

    Example: 未提供 title 時為空
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 title 應為空

  Rule: 後置（狀態）- description 未指定時為空

    Example: 未提供 description 時為空
      When 系統對範本 "mytheme//custom-page" 建立記錄，requester_id "Alice"，slug "custom-page"
      Then 操作成功
      And 範本 "mytheme//custom-page" 的 description 應為空
