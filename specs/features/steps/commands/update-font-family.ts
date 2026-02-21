import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 更新字型家族 {string}，font_family_settings 為 {...json}
 * @description 已認證用戶更新指定字型家族的 font_family_settings
 * @note font_family_settings 為 inline JSON 物件（含引號），需使用 regex 匹配
 * @example
 *   When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
 */
When(/^用戶 "([^"]*)" 更新字型家族 "([^"]*)"，font_family_settings 為 (\{.*\})$/, async function (this: CustomWorld, userName: string, fontFamilyAlias: string, settingsJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const id = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const settings = JSON.parse(settingsJson);
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ font_family_settings: settings }),
  });
  this.lastResponse = response;
});
