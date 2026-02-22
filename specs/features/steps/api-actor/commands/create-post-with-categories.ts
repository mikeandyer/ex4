import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]*)" 建立文章，標題為 "([^"]*)"，categories 為 \[(.+?)\]$/, async function (this: CustomWorld, userName: string, title: string, categoriesRaw: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const categoryRefs = categoriesRaw.split(',').map(s => s.trim().replace(/"/g, ''));
  const categories = categoryRefs.map(ref => {
    return this.ids.get(ref) ?? '00000000-0000-0000-0000-000000000000';
  });

  const response = await fetch(`${this.baseUrl}/api/posts`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, categories }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
