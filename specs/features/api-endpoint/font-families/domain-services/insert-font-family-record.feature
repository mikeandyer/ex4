Feature: InsertFontFamilyRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- fontFamilySettings 必須包含 name、slug、fontFamily

    Example: 缺少必填欄位時操作失敗
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Open Sans" slug "open-sans"
      Then 操作失敗
      And 錯誤訊息應為 "fontFamily is required"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 由系統自動產生

    Example: 新建字型家族記錄具有系統自動產生的 id
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Open Sans" slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作成功
      And FontFamily "FF-NEW" 的 id 不為空

  Rule: 後置（狀態）- themeJsonVersion 未指定時預設為 3

    Example: 未指定 themeJsonVersion 時預設為 3
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Open Sans" slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作成功
      And FontFamily "FF-NEW" 的 theme_json_version 應為 3

  Rule: 後置（狀態）- fontFaces 初始為空陣列

    Example: 新建字型家族的 fontFaces 為空陣列
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Open Sans" slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作成功
      And FontFamily "FF-NEW" 的 font_faces 應為空陣列

  Rule: 後置（狀態）- fontFamilySettings 應包含 name、slug、fontFamily

    Example: fontFamilySettings 正確持久化
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Roboto" slug "roboto" fontFamily "'Roboto', sans-serif" preview "https://example.com/roboto-preview.png"
      Then 操作成功
      And FontFamily "FF-NEW" 的 fontFamilySettings.name 應為 "Roboto"
      And FontFamily "FF-NEW" 的 fontFamilySettings.slug 應為 "roboto"
      And FontFamily "FF-NEW" 的 fontFamilySettings.fontFamily 應為 "'Roboto', sans-serif"
      And FontFamily "FF-NEW" 的 fontFamilySettings.preview 應為 "https://example.com/roboto-preview.png"

  Rule: 後置（狀態）- 建立後可透過 ID 查詢到新建的字型家族

    Example: 建立後可透過 ID 查詢
      When 系統對 FontFamily 建立記錄，fontFamilySettings name "Open Sans" slug "open-sans" fontFamily "'Open Sans', sans-serif"
      Then 操作成功
      And FontFamily "FF-NEW" 應存在
