import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 建立字型家族：
 * @description 已認證用戶建立字型家族，透過 DataTable 指定完整欄位
 * @example
 *   When 用戶 "Admin" 建立字型家族：
 *     | font_family_settings                                                                                            | theme_json_version |
 *     | {"name": "Lato", "slug": "lato", "fontFamily": "'Lato', sans-serif", "preview": "https://example.com/lato.png"} | 3                  |
 */
When('用戶 {string} 建立字型家族：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const row = table.hashes()[0];
  const settings = JSON.parse(row['font_family_settings']);
  const body: Record<string, unknown> = { font_family_settings: settings };
  if (row['theme_json_version']) {
    body['theme_json_version'] = Number(row['theme_json_version']);
  }
  const response = await fetch(`${this.baseUrl}/api/font-families`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(data.slug ?? data.name, data.id);
  }
});
