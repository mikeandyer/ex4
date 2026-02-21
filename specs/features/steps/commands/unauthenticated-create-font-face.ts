import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶為字型家族 {string} 建立字型面，font_face_settings 為 {string}
 * @description 未認證用戶發送 POST /api/font-families/{font_family_id}/font-faces，不帶 Authorization header。
 *   body 為 { font_face_settings: <JSON string> }。
 * @example
 *   When 未認證用戶為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
 */
When('未認證用戶為字型家族 {string} 建立字型面，font_face_settings 為 {}', async function (this: CustomWorld, fontFamilyAlias: string, settingsJson: string) {
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const settings = typeof settingsJson === 'string' ? JSON.parse(settingsJson) : {};
  const response = await fetch(`${this.baseUrl}/api/font-families/${familyId}/font-faces`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ font_face_settings: settings }),
  });
  this.lastResponse = response;
});
