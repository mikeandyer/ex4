import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future',
};

When('用戶 {string} 更新頁面 {string}：', async function (this: CustomWorld, userName: string, pageId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};

  if (row['title'] !== undefined) body.title = row['title'];
  if (row['content'] !== undefined) body.content = row['content'];
  if (row['excerpt'] !== undefined) body.excerpt = row['excerpt'];
  if (row['status'] !== undefined) body.status = statusMap[row['status']] ?? row['status'];
  if (row['comment_status'] !== undefined) body.comment_status = row['comment_status'];
  if (row['ping_status'] !== undefined) body.ping_status = row['ping_status'];
  if (row['slug'] !== undefined) body.slug = row['slug'];
  if (row['password'] !== undefined) body.password = row['password'];
  if (row['template'] !== undefined) body.template = row['template'];
  if (row['menu_order'] !== undefined) body.menu_order = parseInt(row['menu_order']);
  if (row['parent'] !== undefined) {
    if (row['parent'] === '0' || row['parent'] === '') {
      body.parent = 0;
    } else {
      const parentDbId = this.ids.get(row['parent']) ?? row['parent'];
      body.parent = parentDbId;
    }
  }

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
