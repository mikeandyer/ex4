import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章列表，篩選作者為 {string}', async function (this: CustomWorld, authorName: string) {
  const authorId = this.ids.get(authorName);
  if (!authorId) throw new Error(`找不到作者 '${authorName}' 的 ID`);

  const params = new URLSearchParams({ author: authorId });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
