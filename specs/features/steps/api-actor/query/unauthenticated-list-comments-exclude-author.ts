import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，排除作者 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表並排除指定作者
 */
When('未認證用戶查詢留言列表，排除作者 {string}', async function (this: CustomWorld, authorAlias: string) {
  const authorDbId = this.ids.get(authorAlias) ?? authorAlias;
  const params = new URLSearchParams({ author_exclude: authorDbId });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
