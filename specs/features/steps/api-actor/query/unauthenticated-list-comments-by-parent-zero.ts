import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選 parent 為 0
 * @handler Query-Handler
 * @description 未認證用戶篩選頂層留言（parent=0）
 */
When('未認證用戶查詢留言列表，篩選 parent 為 0', async function (this: CustomWorld) {
  const params = new URLSearchParams({ parent: '0' });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
