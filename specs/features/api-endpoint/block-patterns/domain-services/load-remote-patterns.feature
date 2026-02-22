Feature: LoadRemotePatterns

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無參數需求

    Example: 不帶任何參數直接呼叫
      When 系統載入遠端區塊模式
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 快取有效時應直接使用快取中的遠端模式

    Example: 快取未過期時不發送外部請求
      Given 遠端區塊模式快取存在且未過期，包含以下模式：
        | name                     | title          |
        | core/query-standard      | Query Standard |
        | core/social-links-shared | Social Links   |
      When 系統載入遠端區塊模式
      Then 操作成功
      And 系統未發送外部請求
      And 區塊模式 registry 應包含 "core/query-standard"
      And 區塊模式 registry 應包含 "core/social-links-shared"

  Rule: 後置（狀態）- 快取過期或不存在時應向遠端目錄發送請求

    Example: 快取過期時重新載入遠端模式
      Given 遠端區塊模式快取已過期
      And 遠端模式目錄回傳以下模式：
        | name                | title       |
        | core/query-standard | Query Standard |
      When 系統載入遠端區塊模式
      Then 操作成功
      And 系統已發送外部請求
      And 區塊模式 registry 應包含 "core/query-standard"

    Example: 無快取時向遠端目錄發送請求
      Given 遠端區塊模式快取不存在
      And 遠端模式目錄回傳以下模式：
        | name                     | title        |
        | core/social-links-shared | Social Links |
      When 系統載入遠端區塊模式
      Then 操作成功
      And 系統已發送外部請求
      And 區塊模式 registry 應包含 "core/social-links-shared"

  Rule: 後置（狀態）- 載入的遠端模式應儲存至快取且預設過期時間為 1 天

    Example: 遠端模式載入後快取生效
      Given 遠端區塊模式快取不存在
      And 遠端模式目錄回傳以下模式：
        | name                | title          |
        | core/query-standard | Query Standard |
      When 系統載入遠端區塊模式
      Then 操作成功
      And 遠端區塊模式快取應存在
      And 遠端區塊模式快取過期時間應為 1 天

  Rule: 後置（狀態）- 遠端模式應透過註冊機制合併至本地模式集合

    Example: 遠端模式合併至本地 registry
      Given 系統中已註冊以下本地區塊模式：
        | name                | title       |
        | theme/hero-banner   | Hero Banner |
      And 遠端區塊模式快取不存在
      And 遠端模式目錄回傳以下模式：
        | name                | title          |
        | core/query-standard | Query Standard |
      When 系統載入遠端區塊模式
      Then 操作成功
      And 區塊模式 registry 應包含 "theme/hero-banner"
      And 區塊模式 registry 應包含 "core/query-standard"
