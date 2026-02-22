Feature: ApplyFontFamilyUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 字型家族必須存在

    Example: 字型家族不存在時操作失敗
      When 系統對 FontFamily "FF-NONEXISTENT" 執行部分更新，fontFamilySettings name "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- 更新欄位限 name、fontFamily、preview

    Example: 嘗試更新不可變更欄位 slug 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings slug "new-slug"
      Then 操作失敗
      And 錯誤訊息應為 "slug is immutable"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- name 若提供應更新為新值

    Example: 更新 name 成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings name "Open Sans Updated"
      Then 操作成功
      And FontFamily "FF-001" 的 fontFamilySettings.name 應為 "Open Sans Updated"

  Rule: 後置（狀態）- fontFamily 若提供應更新為新值

    Example: 更新 fontFamily 成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings fontFamily "'Open Sans Condensed', sans-serif"
      Then 操作成功
      And FontFamily "FF-001" 的 fontFamilySettings.fontFamily 應為 "'Open Sans Condensed', sans-serif"

  Rule: 後置（狀態）- preview 若提供應更新為新值

    Example: 更新 preview 成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings preview "https://example.com/new-preview.png"
      Then 操作成功
      And FontFamily "FF-001" 的 fontFamilySettings.preview 應為 "https://example.com/new-preview.png"

  Rule: 後置（狀態）- slug 永遠不變

    Example: 更新 name 後 slug 保持不變
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings name "Open Sans Bold"
      Then 操作成功
      And FontFamily "FF-001" 的 fontFamilySettings.slug 應為 "open-sans"

  Rule: 後置（狀態）- 未提供的欄位保持原值

    Example: 僅更新 name 時 fontFamily 保持不變
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統對 FontFamily "FF-001" 執行部分更新，fontFamilySettings name "Open Sans Updated"
      Then 操作成功
      And FontFamily "FF-001" 的 fontFamilySettings.name 應為 "Open Sans Updated"
      And FontFamily "FF-001" 的 fontFamilySettings.fontFamily 應為 "'Open Sans', sans-serif"
