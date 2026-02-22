import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢標籤列表，include 為 \[(.*)\]，排序為 "([^"]*)"$/, async function (this: CustomWorld, includeStr: string, orderby: string) {
  const ids = includeStr.split(',').map(s => s.trim().replace(/^"|"$/g, '')).filter(Boolean);
  const resolvedIds = ids.map(id => this.ids.get(id.trim()) ?? id.trim()).join(',');
  const params = new URLSearchParams({ include: resolvedIds, orderby });
  const response = await fetch(`${this.baseUrl}/api/tags?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
