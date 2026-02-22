import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立選單項目：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['type'] !== undefined) body.type = row['type'];
  if (row['menus'] !== undefined) body.menus = this.ids.get(row['menus']) ?? row['menus'];
  if (row['url'] !== undefined) body.url = row['url'];
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['object'] !== undefined) body.object = row['object'];
  if (row['object_id'] !== undefined) body.object_id = this.ids.get(row['object_id']) ?? row['object_id'];
  if (row['parent'] !== undefined) body.parent = this.ids.get(row['parent']) ?? row['parent'];
  if (row['menu_order'] !== undefined) body.menu_order = Number(row['menu_order']);
  if (row['target'] !== undefined) body.target = row['target'];
  if (row['classes'] !== undefined) body.classes = JSON.parse(row['classes']);
  if (row['attr_title'] !== undefined) body.attr_title = row['attr_title'];
  if (row['description'] !== undefined) body.description = row['description'];
  if (row['status'] !== undefined) body.status = row['status'];

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id && row['title']) this.ids.set(row['title'], data.id);
  }
});
