Feature: 更新標籤
  作為編輯以上角色的用戶
  我想要更新標籤的名稱、描述或其他屬性
  以便修正或改善標籤

  # 參考: https://developer.wordpress.org/rest-api/reference/tags/#update-a-tag

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 未認證用戶更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 manage_categories 能力（Editor 以上）

    Example: Editor 可更新標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作成功
      And 標籤 "TAG-01" 的名稱應為 "Next.js"

    Example: Author 無法更新標籤
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Alice" 更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新標籤
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Dave" 更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新標籤
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Bob" 更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 標籤必須存在

    Example: 更新不存在的標籤回傳 404
      When 用戶 "Charlie" 更新標籤 "NONEXIST"，名稱為 "新標籤"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新標籤名稱
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 更新標籤 "TAG-01"，名稱為 "Next.js"
      Then 操作成功
      And 標籤 "TAG-01" 的名稱應為 "Next.js"

    Example: 更新標籤描述
      Given 系統中有以下標籤：
        | id     | name   | slug   | description |
        | TAG-01 | NextJS | nextjs | 舊描述      |
      When 用戶 "Charlie" 更新標籤 "TAG-01"：
        | description      |
        | React 全端框架   |
      Then 操作成功
      And 標籤 "TAG-01" 的 description 應為 "React 全端框架"

    Example: 更新標籤 slug
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 更新標籤 "TAG-01"：
        | slug       |
        | next-js    |
      Then 操作成功
      And 標籤 "TAG-01" 的 slug 應為 "next-js"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新標籤的 meta
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 更新標籤 "TAG-01"，meta 為 {"color": "blue"}
      Then 操作成功
      And 標籤 "TAG-01" 的 meta 應包含 "color" 為 "blue"

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可更新標籤

    Example: Administrator 更新標籤
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Admin" 更新標籤 "TAG-01"，名稱為 "管理員修改"
      Then 操作成功
      And 標籤 "TAG-01" 的名稱應為 "管理員修改"

  # ==========================================================
  # 多欄位同時更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新名稱、描述和 slug
      Given 系統中有以下標籤：
        | id     | name   | slug   | description |
        | TAG-01 | NextJS | nextjs | 舊描述      |
      When 用戶 "Charlie" 更新標籤 "TAG-01"：
        | name     | description      | slug       |
        | Next.js  | React 全端框架   | next-js    |
      Then 操作成功
      And 標籤 "TAG-01" 的名稱應為 "Next.js"
      And 標籤 "TAG-01" 的 description 應為 "React 全端框架"
      And 標籤 "TAG-01" 的 slug 應為 "next-js"
