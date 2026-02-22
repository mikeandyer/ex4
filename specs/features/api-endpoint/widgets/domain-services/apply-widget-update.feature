Feature: ApplyWidgetUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 小工具必須存在

    Example: 小工具不存在時操作失敗
      When 系統對小工具 "text-999" 執行更新，sidebar "sidebar-2"
      Then 操作失敗

  Rule: 前置（參數）- 提供至少一個可更新欄位

    Example: 提供 sidebar 欄位執行更新
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統對小工具 "text-2" 執行更新，sidebar "sidebar-2"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- sidebar 若提供小工具應從當前側邊欄移至指定的新側邊欄

    Example: 移動小工具到不同側邊欄
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統對小工具 "text-2" 執行更新，sidebar "sidebar-2"
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "sidebar-2"

  Rule: 後置（狀態）- sidebar 為 wp_inactive_widgets 時小工具應移至停用區

    Example: 移動小工具到停用區
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統對小工具 "text-2" 執行更新，sidebar "wp_inactive_widgets"
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "wp_inactive_widgets"

  Rule: 後置（狀態）- instance 若提供小工具的設定應更新為指定值

    Example: 更新小工具設定
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"，instance title "Old Title"
      When 系統對小工具 "text-2" 執行更新，instance title "New Title" content "Updated content"
      Then 操作成功
      And 小工具 "text-2" 的 instance title 應為 "New Title"
      And 小工具 "text-2" 的 instance content 應為 "Updated content"

  Rule: 後置（狀態）- 可同時提供 sidebar 與 instance 同時執行移動與設定更新

    Example: 同時移動與更新設定
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"，instance title "Old Title"
      When 系統對小工具 "text-2" 執行更新，sidebar "sidebar-2"，instance title "New Title"
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "sidebar-2"
      And 小工具 "text-2" 的 instance title 應為 "New Title"
