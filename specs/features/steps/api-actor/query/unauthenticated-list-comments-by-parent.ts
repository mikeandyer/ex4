import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選 parent 為 {string}
 * @handler Query-Handler
 * @description 未認證用戶篩選指定父留言的子留言
 */
When('未認證用戶查詢留言列表，篩選 parent 為 {string}', async function (this: CustomWorld, parentAlias: string) {
  const parentDbId = this.ids.get(parentAlias) ?? parentAlias;
  const params = new URLSearchParams({ parent: parentDbId });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
