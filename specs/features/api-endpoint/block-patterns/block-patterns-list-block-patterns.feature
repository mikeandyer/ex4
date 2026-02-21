Feature: 區塊模式列表
  作為內容編輯者
  我想要查詢所有可用的區塊模式
  以便在編輯器中快速插入預設的版面配置

  # 參考: https://developer.wordpress.org/rest-api/reference/block-patterns/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_posts 能力

    Example: 未認證用戶無法查詢區塊模式列表
      When 未認證用戶查詢區塊模式列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢區塊模式列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 查詢區塊模式列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- 具備 edit_posts 能力的角色可查詢

    Example: Contributor 可查詢區塊模式列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊模式：
        | name                  | title       |
        | core/query-standard   | Standard    |
      When 用戶 "Dave" 查詢區塊模式列表
      Then 操作成功

    Example: Author 可查詢區塊模式列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式：
        | name                  | title       |
        | core/query-standard   | Standard    |
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功

    Example: Editor 可查詢區塊模式列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊模式：
        | name                  | title       |
        | core/query-standard   | Standard    |
      When 用戶 "Charlie" 查詢區塊模式列表
      Then 操作成功

    Example: Administrator 可查詢區塊模式列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊模式：
        | name                  | title       |
        | core/query-standard   | Standard    |
      When 用戶 "Admin" 查詢區塊模式列表
      Then 操作成功

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊的區塊模式

    Example: 查詢結果返回所有區塊模式
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式：
        | name                       | title            | categories     |
        | core/query-standard        | Standard         | query          |
        | core/query-medium          | Image at Left    | query          |
        | core/social-links-shared   | Social Links     | buttons        |
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功
      And 查詢結果應包含 3 個區塊模式

    Example: 查詢結果包含完整欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式：
        | name                  | title    | description       | categories | keywords    | viewportWidth | source  |
        | core/query-standard   | Standard | A standard layout | query      | posts,loop  | 1200          | core    |
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功
      And 查詢結果中第 1 個區塊模式應包含欄位 "name"
      And 查詢結果中第 1 個區塊模式應包含欄位 "title"
      And 查詢結果中第 1 個區塊模式應包含欄位 "description"
      And 查詢結果中第 1 個區塊模式應包含欄位 "content"
      And 查詢結果中第 1 個區塊模式應包含欄位 "categories"
      And 查詢結果中第 1 個區塊模式應包含欄位 "keywords"
      And 查詢結果中第 1 個區塊模式應包含欄位 "viewportWidth"
      And 查詢結果中第 1 個區塊模式應包含欄位 "blockTypes"
      And 查詢結果中第 1 個區塊模式應包含欄位 "inserter"
      And 查詢結果中第 1 個區塊模式應包含欄位 "source"

  # ==========================================================
  # 欄位值驗證
  # ==========================================================

  Rule: 後置（欄位值）- 區塊模式包含正確的欄位值

    Example: 區塊模式的名稱與標題正確
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式：
        | name                  | title    | categories | source |
        | core/query-standard   | Standard | query      | core   |
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功
      And 第 1 個區塊模式的 name 應為 "core/query-standard"
      And 第 1 個區塊模式的 title 應為 "Standard"
      And 第 1 個區塊模式的 source 應為 "core"

    Example: 區塊模式包含 content 區塊標記
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊模式：
        | name                  | title    | categories |
        | core/query-standard   | Standard | query      |
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功
      And 查詢結果中第 1 個區塊模式的 content 不為空

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無區塊模式時返回空陣列

    Example: 系統中無已註冊區塊模式
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中無已註冊區塊模式
      When 用戶 "Alice" 查詢區塊模式列表
      Then 操作成功
      And 查詢結果應包含 0 個區塊模式
