import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新小工具 {string}：', async function (this: CustomWorld, actorName: string, widgetId: string, table: DataTable) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const id = this.ids.get(widgetId) ?? widgetId;
  const row = table.hashes()[0] ?? {};

  const response = await fetch(`${this.baseUrl}/api/widgets/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify(row),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
