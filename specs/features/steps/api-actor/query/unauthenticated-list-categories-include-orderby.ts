import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（include + orderby=include）
When(/^未認證用戶查詢分類列表，include 為 \[([^\]]*)\]，排序為 "([^"]*)"$/, async function (this: CustomWorld, idsStr: string, orderby: string) {
  const aliases = idsStr
    .split(',')
    .map((s) => s.trim().replace(/^"|"$/g, ''))
    .filter((s) => s.length > 0);
  const resolvedIds = aliases.map((alias) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams({ include: resolvedIds.join(','), orderby });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
