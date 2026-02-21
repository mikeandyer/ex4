import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢標籤列表，exclude 為 \[(.*)\]$/, async function (this: CustomWorld, excludeStr: string) {
  const ids = excludeStr.split(',').map(s => s.trim().replace(/^"|"$/g, '')).filter(Boolean);
  const resolvedIds = ids.map(id => this.ids.get(id.trim()) ?? id.trim()).join(',');
  const params = new URLSearchParams({ exclude: resolvedIds });
  const response = await fetch(`${this.baseUrl}/api/tags?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
