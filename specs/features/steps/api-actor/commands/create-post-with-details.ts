import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'draft', '待審': 'pending', '已發布': 'publish',
  '私密': 'private', '排程': 'future',
};

When('用戶 {string} 建立文章：', async function (this: CustomWorld, userName: string, table: DataTable) {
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
  if (row['format']) body.format = row['format'];
  if (row['slug']) body.slug = row['slug'];
  if (row['password']) body.password = row['password'];
  if (row['sticky']) body.sticky = row['sticky'] === 'true';

  if (row['categories']) {
    const catIds = row['categories'].split(',').map((s: string) => s.trim());
    body.categories = catIds.map((id: string) => this.ids.get(id) ?? id);
  }
  if (row['tags']) {
    const tagIds = row['tags'].split(',').map((s: string) => s.trim());
    body.tags = tagIds.map((id: string) => this.ids.get(id) ?? id);
  }

  const response = await fetch(`${this.baseUrl}/api/posts`, {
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
    if (data.id && row['title']) {
      this.ids.set(row['title'], data.id);
    }
  }
});
