import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選文章為 [...]
 * @handler Query-Handler
 * @pattern 篩選文章為 ["POST-001", "POST-002"]  (JSON array format)
 * @description 未認證用戶依多篇文章 ID 篩選留言列表
 */
When(/^未認證用戶查詢留言列表，篩選文章為 \[(.+)\]$/, async function (this: CustomWorld, postListStr: string) {
  const postAliases = JSON.parse(`[${postListStr}]`) as string[];
  const postDbIds = postAliases.map((alias: string) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams();
  for (const id of postDbIds) {
    params.append('post[]', id);
  }

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
