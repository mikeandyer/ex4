import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，after 為 {string}，before 為 {string}
 * @handler Query-Handler
 * @description 未認證用戶篩選指定日期範圍的留言
 */
When('未認證用戶查詢留言列表，after 為 {string}，before 為 {string}', async function (this: CustomWorld, afterDate: string, beforeDate: string) {
  const params = new URLSearchParams({ after: afterDate, before: beforeDate });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
