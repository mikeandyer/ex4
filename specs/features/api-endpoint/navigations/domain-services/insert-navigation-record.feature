Feature: InsertNavigationRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填欄位

    Example: 提供 title 時記錄建立成功
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- type 應固定為 wp_navigation

    Example: 導航的 type 為 wp_navigation
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功
      And 導航的 type 應為 "wp_navigation"

  Rule: 後置（狀態）- status 未指定時應預設為 draft

    Example: 未指定 status 時預設為 draft
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功
      And 導航的 status 應為 "draft"

  Rule: 後置（狀態）- 指定 status 為 publish 時導航狀態應為 publish

    Example: 指定 status 為 publish
      When 系統建立導航記錄，title "Main Navigation"，status "publish"
      Then 操作成功
      And 導航的 status 應為 "publish"

  Rule: 後置（狀態）- 指定 status 為 private 時導航狀態應為 private

    Example: 指定 status 為 private
      When 系統建立導航記錄，title "Main Navigation"，status "private"
      Then 操作成功
      And 導航的 status 應為 "private"

  Rule: 後置（狀態）- 未提供 slug 時系統應從 title 自動生成 slug

    Example: 從 title 自動生成 slug
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功
      And 導航的 slug 應為 "main-navigation"

  Rule: 後置（狀態）- 提供自訂 slug 時導航的 slug 應為指定值

    Example: 自訂 slug 正確寫入
      When 系統建立導航記錄，title "Main Navigation"，slug "custom-nav"
      Then 操作成功
      And 導航的 slug 應為 "custom-nav"

  Rule: 後置（狀態）- 自動生成的 slug 與現有導航碰撞時應加上 -2 後綴

    Example: slug 碰撞時自動加後綴
      Given 系統中有導航 "NAV-EXISTING"，slug "main-navigation"
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功
      And 導航的 slug 應為 "main-navigation-2"

  Rule: 後置（狀態）- date 由系統自動設定為建立當下時間

    Example: 建立時間自動設定
      When 系統建立導航記錄，title "Main Navigation"
      Then 操作成功
      And 導航的 date 不為空

  Rule: 後置（狀態）- content 若提供應儲存區塊標記語言內容

    Example: 提供 content 時正確儲存
      When 系統建立導航記錄，title "Main Navigation"，content "<!-- wp:navigation-link {\"label\":\"Home\",\"url\":\"/\"} /-->"
      Then 操作成功
      And 導航的 content 應為 "<!-- wp:navigation-link {\"label\":\"Home\",\"url\":\"/\"} /-->"
