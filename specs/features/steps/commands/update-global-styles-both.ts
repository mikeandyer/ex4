import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新全域樣式 {string} 的 styles 與 settings：', async function (this: CustomWorld, userName: string, gsId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(gsId) ?? gsId;
  const row = table.hashes()[0] ?? {};
  const styles: Record<string, string> = {};
  const settings: Record<string, string> = {};

  for (const [key, value] of Object.entries(row)) {
    if (key.startsWith('styles_')) {
      styles[key.slice('styles_'.length)] = value;
    } else if (key.startsWith('settings_')) {
      settings[key.slice('settings_'.length)] = value;
    } else {
      styles[key] = value;
    }
  }

  const body: Record<string, unknown> = {};
  if (Object.keys(styles).length > 0) body['styles'] = styles;
  if (Object.keys(settings).length > 0) body['settings'] = settings;

  const response = await fetch(`${this.baseUrl}/api/global-styles/${dbId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
