import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選文章為 {string}
 * @handler Query-Handler
 * @description 未認證用戶依單一文章 ID 篩選留言列表
 */
When('未認證用戶查詢留言列表，篩選文章為 {string}', async function (this: CustomWorld, postAlias: string) {
  const postDbId = this.ids.get(postAlias) ?? postAlias;
  const params = new URLSearchParams({ post: postDbId });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
