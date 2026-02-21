import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶搜尋，關鍵字為 "([^"]*)"，include 為 \[(.+?)\]$/, async function (this: CustomWorld, keyword: string, includeRaw: string) {
  const includeIds = includeRaw
    .split(',')
    .map(s => s.trim().replace(/"/g, ''))
    .map(id => this.ids.get(id) ?? id);

  const params = new URLSearchParams({ search: keyword });
  for (const id of includeIds) {
    params.append('include[]', id);
  }

  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});
