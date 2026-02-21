Feature: 建立分類
  作為編輯以上角色的用戶
  我想要建立一個新分類
  以便組織網站上的文章

  # 參考: https://developer.wordpress.org/rest-api/reference/categories/#create-a-category

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立分類
      When 未認證用戶建立分類，名稱為 "技術"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 manage_categories 能力（Editor 以上）

    Example: Author 無法建立分類
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立分類，名稱為 "技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立分類
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立分類，名稱為 "技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立分類
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立分類，名稱為 "技術"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 名稱為必填

    Example: 未提供名稱無法建立分類
      When 用戶 "Charlie" 建立分類但未提供名稱
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: 名稱為空字串無法建立分類
      When 用戶 "Charlie" 建立分類，名稱為 ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 建立分類的預設值

    Example: 建立分類時 taxonomy 固定為 category
      When 用戶 "Charlie" 建立分類，名稱為 "技術"
      Then 操作成功
      And 分類的 taxonomy 應為 "category"
      And 分類的 count 應為 0
      And 分類的 parent 應為 0
      And 分類的 description 應為 ""

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立分類時自動產生 slug
      When 用戶 "Charlie" 建立分類，名稱為 "Web Development"
      Then 操作成功
      And 分類的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有分類，slug 為 "tech"
      When 用戶 "Charlie" 建立分類，名稱為 "Tech"
      Then 操作成功
      And 分類的 slug 應為 "tech-2"

    Example: 可自訂 slug
      When 用戶 "Charlie" 建立分類，名稱為 "技術文章"，slug 為 "custom-tech"
      Then 操作成功
      And 分類的 slug 應為 "custom-tech"

  # ==========================================================
  # 描述 (description)
  # ==========================================================

  Rule: 後置（描述）- 可設定分類描述

    Example: 建立分類並設定描述
      When 用戶 "Charlie" 建立分類，名稱為 "技術"，description 為 "技術相關文章"
      Then 操作成功
      And 分類的 description 應為 "技術相關文章"

  # ==========================================================
  # 階層結構 (parent)
  # ==========================================================

  Rule: 後置（階層）- 支援父子階層結構

    Example: 建立子分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 建立分類，名稱為 "前端"，parent 為 "CAT-01"
      Then 操作成功
      And 分類的 parent 應為 "CAT-01"

    Example: 建立多層巢狀子分類
      Given 系統中有以下分類：
        | id     | name   | slug     | parent |
        | CAT-01 | 技術   | tech     | 0      |
        | CAT-02 | 前端   | frontend | CAT-01 |
      When 用戶 "Charlie" 建立分類，名稱為 "React"，parent 為 "CAT-02"
      Then 操作成功
      And 分類的 parent 應為 "CAT-02"

  Rule: 前置（階層驗證）- parent 必須為有效的分類 ID

    Example: parent 為不存在的分類 ID 應失敗
      When 用戶 "Charlie" 建立分類，名稱為 "子分類"，parent 為 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "parent category not found"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立分類並設定 meta
      When 用戶 "Charlie" 建立分類，名稱為 "技術"，meta 為 {"icon": "code"}
      Then 操作成功
      And 分類的 meta 應包含 "icon" 為 "code"

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可建立分類

    Example: Administrator 建立分類
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 建立分類，名稱為 "管理員分類"
      Then 操作成功
      And 分類的名稱應為 "管理員分類"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的分類

    Example: 建立包含完整欄位的分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 建立分類：
        | name   | description  | slug        | parent |
        | 前端   | 前端開發文章 | frontend    | CAT-01 |
      Then 操作成功
      And 分類的名稱應為 "前端"
      And 分類的 description 應為 "前端開發文章"
      And 分類的 slug 應為 "frontend"
      And 分類的 parent 應為 "CAT-01"
      And 分類的 taxonomy 應為 "category"
