import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 渲染區塊 {string}，post_id 為 {string}', async function (this: CustomWorld, userName: string, blockName: string, postId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedPostId = this.ids.get(postId) ?? postId;

  const response = await fetch(`${this.baseUrl}/api/block-renderer/${encodeURIComponent(blockName)}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ post_id: resolvedPostId }),
  });

  this.lastResponse = response;
});
