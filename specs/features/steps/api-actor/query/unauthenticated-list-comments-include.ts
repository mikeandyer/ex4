import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，include 為 [...]
 * @handler Query-Handler
 * @pattern include 為 ["CMT-001", "CMT-003"]  (JSON array format)
 * @description 未認證用戶僅查詢指定留言 ID
 */
When(/^未認證用戶查詢留言列表，include 為 \[(.+)\]$/, async function (this: CustomWorld, includeListStr: string) {
  const aliases = JSON.parse(`[${includeListStr}]`) as string[];
  const dbIds = aliases.map((alias: string) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams();
  for (const id of dbIds) {
    params.append('include[]', id);
  }

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
