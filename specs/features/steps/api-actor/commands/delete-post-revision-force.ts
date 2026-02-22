import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^用戶 "([^"]*)" 刪除文章 "([^"]*)" 的修訂版本 "([^"]*)"，force 為 (true|false)$/, async function (this: CustomWorld, userName: string, postId: string, revisionId: string, force: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(postId) ?? postId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/posts/${parentDbId}/revisions/${revDbId}?force=${force}`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
