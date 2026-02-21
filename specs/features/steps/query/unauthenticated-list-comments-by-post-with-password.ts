import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選文章為 {string}，密碼為 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢密碼保護文章的留言（帶 password 參數）
 */
When('未認證用戶查詢留言列表，篩選文章為 {string}，密碼為 {string}', async function (this: CustomWorld, postAlias: string, password: string) {
  const postDbId = this.ids.get(postAlias) ?? postAlias;
  const params = new URLSearchParams({ post: postDbId, password });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
