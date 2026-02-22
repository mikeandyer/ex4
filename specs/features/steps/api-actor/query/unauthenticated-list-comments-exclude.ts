import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，exclude 為 [...]
 * @handler Query-Handler
 * @pattern exclude 為 ["CMT-002"]  (JSON array format)
 * @description 未認證用戶排除指定留言 ID
 */
When(/^未認證用戶查詢留言列表，exclude 為 \[(.+)\]$/, async function (this: CustomWorld, excludeListStr: string) {
  const aliases = JSON.parse(`[${excludeListStr}]`) as string[];
  const dbIds = aliases.map((alias: string) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams();
  for (const id of dbIds) {
    params.append('exclude[]', id);
  }

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
