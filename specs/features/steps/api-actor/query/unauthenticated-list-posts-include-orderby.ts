import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢文章列表，include 為 \[(.+?)\]，排序為 "([^"]*)"$/, async function (this: CustomWorld, includeRaw: string, orderby: string) {
  const ids = includeRaw.split(',').map(s => s.trim().replace(/"/g, '')).map(ref => {
    return this.ids.get(ref) ?? '00000000-0000-0000-0000-000000000000';
  });

  const params = new URLSearchParams({ include: ids.join(','), orderby });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
