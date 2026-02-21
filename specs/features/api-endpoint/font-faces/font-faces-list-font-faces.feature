Feature: 字型面列表
  作為已認證的用戶
  我想要查詢特定字型家族下的所有字型面
  以便了解該字型家族可用的字型變體

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-faces-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型面列表
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 未認證用戶查詢字型家族 "FF-001" 的字型面列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 read 能力

    Example: Subscriber 無法查詢字型面列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Frank" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 可查詢字型面列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功

  # ==========================================================
  # 父資源存在性
  # ==========================================================

  Rule: 前置（父資源）- 父字型家族必須存在

    Example: 查詢不存在字型家族的字型面列表回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢字型家族 "NONEXIST" 的字型面列表
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回指定字型家族下的所有字型面

    Example: 查詢字型面列表返回所有字型面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight | src                            |
        | FC-001 | Open Sans  | normal    | 400        | https://example.com/os-400.woff2 |
        | FC-002 | Open Sans  | italic    | 400        | https://example.com/os-400i.woff2 |
        | FC-003 | Open Sans  | normal    | 700        | https://example.com/os-700.woff2 |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 3 個字型面

    Example: 無字型面時返回空列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 0 個字型面

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型面完整資訊

    Example: 字型面列表包含完整欄位
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight | fontDisplay | src                              |
        | FC-001 | Open Sans  | normal    | 400        | swap        | https://example.com/os-400.woff2 |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 第 1 個字型面應包含欄位 "id"
      And 第 1 個字型面應包含欄位 "theme_json_version"
      And 第 1 個字型面應包含欄位 "parent"
      And 第 1 個字型面的 font_face_settings 應包含 "fontFamily" 為 "Open Sans"
      And 第 1 個字型面的 font_face_settings 應包含 "fontStyle" 為 "normal"
      And 第 1 個字型面的 font_face_settings 應包含 "fontWeight" 為 "400"
      And 第 1 個字型面的 font_face_settings 應包含 "fontDisplay" 為 "swap"
      And 第 1 個字型面的 font_face_settings 應包含 "src"

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有 12 個字型面
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個字型面
      And 查詢結果的 total 應為 12
      And 查詢結果的 total_pages 應為 3

  # ==========================================================
  # 字型面隔離
  # ==========================================================

  Rule: 後置（隔離）- 只返回指定字型家族下的字型面

    Example: 不同字型家族的字型面互不影響
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
        | FF-002 | Roboto    | roboto    | 'Roboto', sans-serif    |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
        | FC-002 | Open Sans  | italic    | 400        |
      And 字型家族 "FF-002" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-003 | Roboto     | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 2 個字型面
