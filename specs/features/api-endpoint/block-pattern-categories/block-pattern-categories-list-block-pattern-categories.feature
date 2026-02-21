Feature: 區塊模式分類列表
  作為內容編輯者
  我想要查詢所有區塊模式分類
  以便了解區塊模式的分類方式

  # 參考: https://developer.wordpress.org/rest-api/reference/block-pattern-categories/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_posts 能力

    Example: 未認證用戶無法查詢區塊模式分類列表
      When 未認證用戶查詢區塊模式分類列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢區塊模式分類列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 查詢區塊模式分類列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- 具備 edit_posts 能力的角色可查詢

    Example: Contributor 可查詢區塊模式分類列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊模式分類：
        | name    | label   |
        | buttons | Buttons |
      When 用戶 "Dave" 查詢區塊模式分類列表
      Then 操作成功

    Example: Author 可查詢區塊模式分類列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式分類：
        | name    | label   |
        | buttons | Buttons |
      When 用戶 "Alice" 查詢區塊模式分類列表
      Then 操作成功

    Example: Editor 可查詢區塊模式分類列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊模式分類：
        | name    | label   |
        | buttons | Buttons |
      When 用戶 "Charlie" 查詢區塊模式分類列表
      Then 操作成功

    Example: Administrator 可查詢區塊模式分類列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊模式分類：
        | name    | label   |
        | buttons | Buttons |
      When 用戶 "Admin" 查詢區塊模式分類列表
      Then 操作成功

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊的區塊模式分類

    Example: 查詢結果返回所有區塊模式分類
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式分類：
        | name      | label      | description                    |
        | buttons   | Buttons    | A collection of button layouts |
        | columns   | Columns    | Multi-column layouts           |
        | featured  | Featured   | A set of featured patterns     |
        | gallery   | Gallery    | A collection of gallery layouts|
        | header    | Headers    | A collection of header layouts |
        | text      | Text       | A collection of text layouts   |
      When 用戶 "Alice" 查詢區塊模式分類列表
      Then 操作成功
      And 查詢結果應包含 6 個區塊模式分類

    Example: 查詢結果包含完整欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式分類：
        | name    | label   | description                    |
        | buttons | Buttons | A collection of button layouts |
      When 用戶 "Alice" 查詢區塊模式分類列表
      Then 操作成功
      And 查詢結果中第 1 個區塊模式分類應包含欄位 "name"
      And 查詢結果中第 1 個區塊模式分類應包含欄位 "label"
      And 查詢結果中第 1 個區塊模式分類應包含欄位 "description"

  # ==========================================================
  # 欄位值驗證
  # ==========================================================

  Rule: 後置（欄位值）- 分類包含正確的欄位值

    Example: 區塊模式分類的名稱與標籤正確
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式分類：
        | name    | label   | description                    |
        | buttons | Buttons | A collection of button layouts |
        | columns | Columns | Multi-column layouts           |
      When 用戶 "Alice" 查詢區塊模式分類列表
      Then 操作成功
      And 第 1 個區塊模式分類的 name 應為 "buttons"
      And 第 1 個區塊模式分類的 label 應為 "Buttons"
      And 第 2 個區塊模式分類的 name 應為 "columns"
      And 第 2 個區塊模式分類的 label 應為 "Columns"

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無區塊模式分類時返回空陣列

    Example: 系統中無已註冊區塊模式分類
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中無已註冊區塊模式分類
      When 用戶 "Alice" 查詢區塊模式分類列表
      Then 操作成功
      And 查詢結果應包含 0 個區塊模式分類
