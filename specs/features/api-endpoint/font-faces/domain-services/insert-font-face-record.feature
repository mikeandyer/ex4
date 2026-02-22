Feature: InsertFontFaceRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父字型家族必須存在

    Example: 父字型家族不存在時操作失敗
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-NONEXISTENT"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- fontFaceSettings 必須包含 fontFamily 與 src

    Example: fontFaceSettings 缺少必填欄位時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans"
      Then 操作失敗
      And 錯誤訊息應為 "src is required"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 由系統自動產生

    Example: 新建字型面記錄具有系統自動產生的 id
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作成功
      And FontFace "FACE-NEW" 的 id 不為空

  Rule: 後置（狀態）- parent 應設為父字型家族的 ID

    Example: 新建字型面的 parent 為指定的父字型家族
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作成功
      And FontFace "FACE-NEW" 的 parent 應為 "FF-001"

  Rule: 後置（狀態）- fontFaceSettings 應包含所有提供的設定值

    Example: 提供完整設定值時 fontFaceSettings 正確持久化
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans-italic.woff2" fontStyle "italic" fontWeight "700"
      Then 操作成功
      And FontFace "FACE-NEW" 的 fontFaceSettings.fontFamily 應為 "Open Sans"
      And FontFace "FACE-NEW" 的 fontFaceSettings.src 應為 "https://example.com/open-sans-italic.woff2"
      And FontFace "FACE-NEW" 的 fontFaceSettings.fontStyle 應為 "italic"
      And FontFace "FACE-NEW" 的 fontFaceSettings.fontWeight 應為 "700"

  Rule: 後置（狀態）- 建立後可透過字型面列表查詢到新建的字型面

    Example: 建立後在字型面列表中可查詢到
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace 建立記錄，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作成功
      And 字型家族 "FF-001" 的字型面列表應包含 FontFace "FACE-NEW"
