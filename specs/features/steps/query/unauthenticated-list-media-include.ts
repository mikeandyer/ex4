import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢媒體列表，include 為 \[(.+)\]$/, async function (this: CustomWorld, includeStr: string) {
  const ids = JSON.parse(`[${includeStr}]`) as string[];
  const dbIds = ids.map((id: string) => this.ids.get(id) ?? id);
  const params = new URLSearchParams({ include: dbIds.join(',') });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
