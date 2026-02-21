import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]*)" 建立文章，標題為 "([^"]*)"，tags 為 \[(.+?)\]$/, async function (this: CustomWorld, userName: string, title: string, tagsRaw: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const tagRefs = tagsRaw.split(',').map(s => s.trim().replace(/"/g, ''));
  const tags = tagRefs.map(ref => {
    const dbId = this.ids.get(ref);
    if (!dbId) throw new Error(`找不到標籤 '${ref}' 的 ID`);
    return dbId;
  });

  const response = await fetch(`${this.baseUrl}/api/posts`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, tags }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
