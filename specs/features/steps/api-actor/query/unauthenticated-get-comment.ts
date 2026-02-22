import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言 {string}
 * @handler Query-Handler
 * @description 未認證用戶透過 ID 查詢單一留言（GET /api/comments/:id）
 */
When('未認證用戶查詢留言 {string}', async function (this: CustomWorld, commentAlias: string) {
  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`);
  this.lastResponse = response;
});
