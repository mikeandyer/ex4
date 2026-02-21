import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶搜尋，關鍵字為 "([^"]*)"，exclude 為 \[(.+?)\]$/, async function (this: CustomWorld, keyword: string, excludeRaw: string) {
  const excludeIds = excludeRaw
    .split(',')
    .map(s => s.trim().replace(/"/g, ''))
    .map(id => this.ids.get(id) ?? id);

  const params = new URLSearchParams({ search: keyword });
  for (const id of excludeIds) {
    params.append('exclude[]', id);
  }

  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});
