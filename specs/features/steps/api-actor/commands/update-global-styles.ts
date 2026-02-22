import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新全域樣式 {string}：', async function (this: CustomWorld, userName: string, gsId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(gsId) ?? gsId;
  const row = table.hashes()[0] ?? {};
  const body: Record<string, unknown> = {};
  if (row['styles']) body['styles'] = JSON.parse(row['styles']);
  if (row['settings']) body['settings'] = JSON.parse(row['settings']);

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
