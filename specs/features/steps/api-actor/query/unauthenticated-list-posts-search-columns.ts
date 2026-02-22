import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢文章列表，搜尋 "([^"]*)"，search_columns 為 \[(.+?)\]$/, async function (this: CustomWorld, keyword: string, columnsRaw: string) {
  const columns = columnsRaw.split(',').map(s => s.trim().replace(/"/g, ''));
  const params = new URLSearchParams({ search: keyword, search_columns: columns.join(',') });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
