import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，篩選作者為 {string}', async function (this: CustomWorld, authorName: string) {
  let authorId = this.ids.get(authorName);
  if (!authorId) {
    const user = await this.prisma.user.findFirst({ where: { username: authorName } });
    if (!user) throw new Error(`找不到用戶 '${authorName}' 的 ID`);
    authorId = user.id;
    this.ids.set(authorName, user.id);
  }

  const params = new URLSearchParams({ author: authorId });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，排除作者 {string}', async function (this: CustomWorld, authorName: string) {
  let authorId = this.ids.get(authorName);
  if (!authorId) {
    const user = await this.prisma.user.findFirst({ where: { username: authorName } });
    if (!user) throw new Error(`找不到用戶 '${authorName}' 的 ID`);
    authorId = user.id;
    this.ids.set(authorName, user.id);
  }

  const params = new URLSearchParams({ author_exclude: authorId });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
