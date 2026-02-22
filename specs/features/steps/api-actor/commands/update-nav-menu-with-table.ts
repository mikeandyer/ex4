import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新導覽選單 {string}：', async function (this: CustomWorld, userName: string, menuId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(menuId) ?? menuId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['name'] !== undefined) body.name = row['name'];
  if (row['slug'] !== undefined) body.slug = row['slug'];
  if (row['description'] !== undefined) body.description = row['description'];
  if (row['auto_add'] !== undefined) body.auto_add = row['auto_add'] === 'true';
  if (row['locations'] !== undefined) body.locations = JSON.parse(row['locations']);
  if (row['meta'] !== undefined) body.meta = JSON.parse(row['meta']);

  const response = await fetch(`${this.baseUrl}/api/nav-menus/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
