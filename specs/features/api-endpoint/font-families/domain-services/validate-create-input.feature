Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 系統中不得已存在相同 slug 的字型家族

    Example: slug 已存在時操作失敗
      Given 系統中有字型家族 "FF-EXISTING"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Open Sans Copy" slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作失敗
      And 錯誤訊息應為 "slug already exists"

  Rule: 前置（參數）- fontFamilySettings 為必填

    Example: 未提供 fontFamilySettings 時操作失敗
      When 系統驗證建立字型家族輸入，fontFamilySettings 未提供
      Then 操作失敗
      And 錯誤訊息應為 "font_family_settings is required"

  Rule: 前置（參數）- fontFamilySettings.name 為必填

    Example: 缺少 name 時操作失敗
      When 系統驗證建立字型家族輸入，fontFamilySettings slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  Rule: 前置（參數）- fontFamilySettings.slug 為必填

    Example: 缺少 slug 時操作失敗
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Open Sans" fontFamily "'Open Sans', sans-serif"
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

  Rule: 前置（參數）- fontFamilySettings.fontFamily 為必填

    Example: 缺少 fontFamily 時操作失敗
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Open Sans" slug "open-sans"
      Then 操作失敗
      And 錯誤訊息應為 "fontFamily is required"

  Rule: 前置（參數）- themeJsonVersion 為選填且有效值為 2 或 3

    Example: themeJsonVersion 為無效值時操作失敗
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Open Sans" slug "open-sans" fontFamily "'Open Sans', sans-serif"，themeJsonVersion 1
      Then 操作失敗
      And 錯誤訊息應為 "invalid theme_json_version"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 必填欄位齊全且 slug 唯一時驗證成功

    Example: 提供完整必填欄位驗證成功
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Roboto" slug "roboto" fontFamily "'Roboto', sans-serif"
      Then 操作成功

  Rule: 後置（狀態）- 提供選填欄位 preview 時驗證成功

    Example: 提供 preview 驗證成功
      When 系統驗證建立字型家族輸入，fontFamilySettings name "Roboto" slug "roboto" fontFamily "'Roboto', sans-serif" preview "https://example.com/roboto-preview.png"
      Then 操作成功
