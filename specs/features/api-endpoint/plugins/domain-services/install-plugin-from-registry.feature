Feature: InstallPluginFromRegistry

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- slug 指定安裝來源

    Example: 系統從套件庫下載指定 slug 的外掛
      When 系統從套件庫安裝外掛，slug "akismet"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 name 不為空

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 新的 Plugin 記錄應建立並可被系統識別

    Example: 安裝後外掛記錄存在
      When 系統從套件庫安裝外掛，slug "akismet"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 plugin 應為 "akismet/akismet"

  Rule: 後置（狀態）- 未指定 status 時預設為 inactive

    Example: 未指定 status 時外掛預設停用
      When 系統從套件庫安裝外掛，slug "akismet"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"

  Rule: 後置（狀態）- 指定 status 為 active 時外掛安裝後自動啟用

    Example: 指定 active 時外掛安裝後啟用
      When 系統從套件庫安裝外掛，slug "akismet"，status "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

  Rule: 後置（狀態）- 指定 status 為 inactive 時外掛安裝後維持停用

    Example: 指定 inactive 時外掛安裝後停用
      When 系統從套件庫安裝外掛，slug "akismet"，status "inactive"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"

  Rule: 後置（狀態）- 安裝成功後應回傳完整外掛資訊

    Example: 安裝後回傳外掛名稱與版本
      When 系統從套件庫安裝外掛，slug "akismet"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 name 不為空
      And 外掛 "akismet/akismet" 的 version 不為空
