Feature: 取得網址詳細資訊
  作為具有編輯文章能力的用戶
  我想要擷取遠端網址的中繼資料
  以便在區塊編輯器中產生豐富的連結預覽

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-url-details-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得網址詳細資訊
      When 未認證用戶取得網址詳細資訊，url 為 "https://example.com"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 用戶需具備 edit_posts 能力（Contributor 以上）

    Example: Subscriber 無法取得網址詳細資訊
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- Contributor 以上角色可取得網址詳細資訊

    Example: Contributor 可取得網址詳細資訊
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 遠端網址 "https://example.com" 回應正常
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功

    Example: Author 可取得網址詳細資訊
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 遠端網址 "https://example.com" 回應正常
      When 用戶 "Charlie" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功

    Example: Editor 可取得網址詳細資訊
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 遠端網址 "https://example.com" 回應正常
      When 用戶 "Dave" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功

    Example: Administrator 可取得網址詳細資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 遠端網址 "https://example.com" 回應正常
      When 用戶 "Admin" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功

  # ==========================================================
  # url 參數驗證
  # ==========================================================

  Rule: 前置（必填）- url 參數為必要且格式須合法

    Example: 未提供 url 參數應失敗
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 取得網址詳細資訊，未提供 url
      Then 操作失敗
      And 錯誤訊息應為 "url is required"

    Example: 無效 url 格式應失敗
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "not-a-valid-url"
      Then 操作失敗
      And 錯誤訊息應為 "invalid url format"

    Example: 空字串 url 應失敗
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 取得網址詳細資訊，url 為 ""
      Then 操作失敗
      And 錯誤訊息應為 "url is required"

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 成功時回傳網頁中繼資料

    Example: 回傳完整的網頁中繼資料
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 遠端網址 "https://example.com" 回應包含：
        | title        | icon                          | description      | image                          |
        | Example Site | https://example.com/favicon.ico | An example site | https://example.com/og-image.jpg |
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功
      And 查詢結果應包含欄位 "title" 為 "Example Site"
      And 查詢結果應包含欄位 "icon" 為 "https://example.com/favicon.ico"
      And 查詢結果應包含欄位 "description" 為 "An example site"
      And 查詢結果應包含欄位 "image" 為 "https://example.com/og-image.jpg"

    Example: 網頁缺少部分中繼資料時對應欄位為空字串
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 遠端網址 "https://minimal.example.com" 回應包含：
        | title      | icon | description | image |
        | Minimal    |      |             |       |
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "https://minimal.example.com"
      Then 操作成功
      And 查詢結果應包含欄位 "title" 為 "Minimal"
      And 查詢結果應包含欄位 "icon" 為 ""
      And 查詢結果應包含欄位 "description" 為 ""
      And 查詢結果應包含欄位 "image" 為 ""

  # ==========================================================
  # 遠端網址無法存取
  # ==========================================================

  Rule: 前置（可達性）- 遠端網址必須可存取

    Example: 遠端網址無法存取時回傳錯誤
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 遠端網址 "https://unreachable.example.com" 無法存取
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "https://unreachable.example.com"
      Then 操作失敗
      And 錯誤訊息應為 "unable to retrieve url details"

  # ==========================================================
  # 回應欄位皆為唯讀
  # ==========================================================

  Rule: 後置（唯讀）- 所有回應欄位皆為唯讀

    Example: 回應欄位不可寫入
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 遠端網址 "https://example.com" 回應包含：
        | title        | icon                          | description      | image                          |
        | Example Site | https://example.com/favicon.ico | An example site | https://example.com/og-image.jpg |
      When 用戶 "Bob" 取得網址詳細資訊，url 為 "https://example.com"
      Then 操作成功
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "icon"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "image"
