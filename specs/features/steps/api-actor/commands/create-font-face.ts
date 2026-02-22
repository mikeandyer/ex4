import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 為字型家族 {string} 建立字型面，font_face_settings 為 {string}
 * @description 已認證用戶發送 POST /api/font-families/{font_family_id}/font-faces。
 *   body 為 { font_face_settings: <JSON string> }。
 * @example
 *   When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os-400.woff2"}
 */
When('用戶 {string} 為字型家族 {string} 建立字型面，font_face_settings 為 {}', async function (this: CustomWorld, userName: string, fontFamilyAlias: string, settingsJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const settings = typeof settingsJson === 'string' ? JSON.parse(settingsJson) : {};
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify({ font_face_settings: settings }),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(`${fontFamilyAlias}_face`, data.id);
  }
});
