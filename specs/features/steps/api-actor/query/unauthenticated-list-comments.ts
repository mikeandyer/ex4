import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表（GET /api/comments，無 Authorization header）
 */
When('未認證用戶查詢留言列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/comments`);
  this.lastResponse = response;
});
