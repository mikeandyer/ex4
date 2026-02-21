Feature: 更新分類
  作為編輯以上角色的用戶
  我想要更新分類的名稱、描述或其他屬性
  以便修正或改善分類

  # 參考: https://developer.wordpress.org/rest-api/reference/categories/#update-a-category

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 未認證用戶更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 manage_categories 能力（Editor 以上）

    Example: Editor 可更新分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作成功
      And 分類 "CAT-01" 的名稱應為 "新技術"

    Example: Author 無法更新分類
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Alice" 更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新分類
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Dave" 更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新分類
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Bob" 更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 分類必須存在

    Example: 更新不存在的分類回傳 404
      When 用戶 "Charlie" 更新分類 "NONEXIST"，名稱為 "新分類"
      Then 操作失敗
      And 錯誤訊息應為 "category not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新分類名稱
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"，名稱為 "新技術"
      Then 操作成功
      And 分類 "CAT-01" 的名稱應為 "新技術"

    Example: 更新分類描述
      Given 系統中有以下分類：
        | id     | name   | slug   | description | parent |
        | CAT-01 | 技術   | tech   | 舊描述      | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"：
        | description  |
        | 新的技術描述 |
      Then 操作成功
      And 分類 "CAT-01" 的 description 應為 "新的技術描述"

    Example: 更新分類 slug
      Given 系統中有以下分類：
        | id     | name   | slug     | parent |
        | CAT-01 | 技術   | tech     | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"：
        | slug      |
        | new-tech  |
      Then 操作成功
      And 分類 "CAT-01" 的 slug 應為 "new-tech"

  # ==========================================================
  # 階層結構 (parent)
  # ==========================================================

  Rule: 後置（階層）- 可變更分類的父子關係

    Example: 將頂層分類移為子分類
      Given 系統中有以下分類：
        | id     | name   | slug     | parent |
        | CAT-01 | 技術   | tech     | 0      |
        | CAT-02 | 前端   | frontend | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-02"：
        | parent |
        | CAT-01 |
      Then 操作成功
      And 分類 "CAT-02" 的 parent 應為 "CAT-01"

    Example: 將子分類移為頂層分類
      Given 系統中有以下分類：
        | id     | name   | slug     | parent |
        | CAT-01 | 技術   | tech     | 0      |
        | CAT-02 | 前端   | frontend | CAT-01 |
      When 用戶 "Charlie" 更新分類 "CAT-02"：
        | parent |
        | 0      |
      Then 操作成功
      And 分類 "CAT-02" 的 parent 應為 0

  Rule: 前置（階層驗證）- parent 不可造成循環參照

    Example: parent 不可為自身
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"：
        | parent |
        | CAT-01 |
      Then 操作失敗
      And 錯誤訊息應為 "category cannot be its own parent"

    Example: parent 為不存在的分類 ID 應失敗
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"：
        | parent   |
        | NONEXIST |
      Then 操作失敗
      And 錯誤訊息應為 "parent category not found"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新分類的 meta
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"，meta 為 {"icon": "laptop"}
      Then 操作成功
      And 分類 "CAT-01" 的 meta 應包含 "icon" 為 "laptop"

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可更新分類

    Example: Administrator 更新分類
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Admin" 更新分類 "CAT-01"，名稱為 "管理員修改"
      Then 操作成功
      And 分類 "CAT-01" 的名稱應為 "管理員修改"

  # ==========================================================
  # 多欄位同時更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新名稱、描述和 slug
      Given 系統中有以下分類：
        | id     | name   | slug   | description | parent |
        | CAT-01 | 技術   | tech   | 舊描述      | 0      |
      When 用戶 "Charlie" 更新分類 "CAT-01"：
        | name     | description  | slug       |
        | 新技術   | 新描述       | new-tech   |
      Then 操作成功
      And 分類 "CAT-01" 的名稱應為 "新技術"
      And 分類 "CAT-01" 的 description 應為 "新描述"
      And 分類 "CAT-01" 的 slug 應為 "new-tech"
