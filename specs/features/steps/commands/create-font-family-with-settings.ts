import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 建立字型家族，font_family_settings 為 {...json}
 * @description 已認證用戶建立字型家族，透過 inline JSON 指定 font_family_settings
 * @note font_family_settings 為 inline JSON 物件（含引號），需使用 regex 匹配
 * @example
 *   When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Roboto", "slug": "roboto", "fontFamily": "'Roboto', sans-serif"}
 */
When(/^用戶 "([^"]*)" 建立字型家族，font_family_settings 為 (\{.*\})$/, async function (this: CustomWorld, userName: string, settingsJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const settings = JSON.parse(settingsJson);
  const response = await fetch(`${this.baseUrl}/api/font-families`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ font_family_settings: settings }),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(data.slug ?? data.name, data.id);
  }
});
