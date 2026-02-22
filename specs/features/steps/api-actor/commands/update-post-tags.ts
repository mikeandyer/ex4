import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]*)" 更新文章 "([^"]*)"，tags 為 \[(.*?)\]$/, async function (this: CustomWorld, userName: string, postId: string, tagsRaw: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  let tags: unknown[] = [];
  if (tagsRaw.trim()) {
    const tagRefs = tagsRaw.split(',').map(s => s.trim().replace(/"/g, ''));
    tags = tagRefs.map(ref => {
      return this.ids.get(ref) ?? '00000000-0000-0000-0000-000000000000';
    });
  }

  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ tags }),
  });

  this.lastResponse = response;
});
