import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（exclude 篩選）
When(/^未認證用戶查詢分類列表，exclude 為 \[([^\]]*)\]$/, async function (this: CustomWorld, idsStr: string) {
  const aliases = idsStr
    .split(',')
    .map((s) => s.trim().replace(/^"|"$/g, ''))
    .filter((s) => s.length > 0);
  const resolvedIds = aliases.map((alias) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams({ exclude: resolvedIds.join(',') });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
