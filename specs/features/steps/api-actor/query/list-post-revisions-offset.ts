import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢文章 {string} 的修訂版本列表，offset 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, postId: string, offset: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(postId) ?? postId;

  const response = await fetch(`${this.baseUrl}/api/posts/${parentDbId}/revisions?offset=${offset}&per_page=${perPage}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
