import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future',
};

When('用戶 {string} 建立頁面：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};

  if (row['title']) body.title = row['title'];
  if (row['content']) body.content = row['content'];
  if (row['excerpt']) body.excerpt = row['excerpt'];
  if (row['status']) body.status = statusMap[row['status']] ?? row['status'];
  if (row['comment_status']) body.comment_status = row['comment_status'];
  if (row['ping_status']) body.ping_status = row['ping_status'];
  if (row['slug']) body.slug = row['slug'];
  if (row['password'] !== undefined) body.password = row['password'];
  if (row['template']) body.template = row['template'];
  if (row['menu_order'] !== undefined) body.menu_order = parseInt(row['menu_order']);
  if (row['parent']) {
    const parentDbId = this.ids.get(row['parent']) ?? row['parent'];
    body.parent = parentDbId;
  }

  const response = await fetch(`${this.baseUrl}/api/pages`, {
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
