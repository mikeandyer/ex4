import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新選單項目 {string}：', async function (this: CustomWorld, userName: string, itemId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(itemId) ?? itemId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['url'] !== undefined) body.url = row['url'];
  if (row['status'] !== undefined) body.status = row['status'];
  if (row['parent'] !== undefined) body.parent = this.ids.get(row['parent']) ?? row['parent'];
  if (row['menu_order'] !== undefined) body.menu_order = Number(row['menu_order']);
  if (row['target'] !== undefined) body.target = row['target'];
  if (row['attr_title'] !== undefined) body.attr_title = row['attr_title'];
  if (row['description'] !== undefined) body.description = row['description'];
  if (row['classes'] !== undefined) body.classes = JSON.parse(row['classes']);

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
