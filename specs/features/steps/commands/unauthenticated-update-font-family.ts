import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 未認證用戶更新字型家族 {string}，font_family_settings 為 {...json}
 * @description 未認證用戶更新指定字型家族（不帶 Authorization header）
 * @note font_family_settings 為 inline JSON 物件（含引號），需使用 regex 匹配
 * @example
 *   When 未認證用戶更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
 */
When(/^未認證用戶更新字型家族 "([^"]*)"，font_family_settings 為 (\{.*\})$/, async function (this: CustomWorld, fontFamilyAlias: string, settingsJson: string) {
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const settings = JSON.parse(settingsJson);
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ font_family_settings: settings }),
  });
  this.lastResponse = response;
});
