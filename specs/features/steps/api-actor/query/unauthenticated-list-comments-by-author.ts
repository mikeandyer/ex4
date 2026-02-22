import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選作者為 {string}
 * @handler Query-Handler
 * @description 未認證用戶依作者 ID 篩選留言列表
 */
When('未認證用戶查詢留言列表，篩選作者為 {string}', async function (this: CustomWorld, authorAlias: string) {
  const authorDbId = this.ids.get(authorAlias) ?? authorAlias;
  const params = new URLSearchParams({ author: authorDbId });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
