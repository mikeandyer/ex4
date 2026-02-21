import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢媒體列表，exclude 為 \[(.+)\]$/, async function (this: CustomWorld, excludeStr: string) {
  const ids = JSON.parse(`[${excludeStr}]`) as string[];
  const dbIds = ids.map((id: string) => this.ids.get(id) ?? id);
  const params = new URLSearchParams({ exclude: dbIds.join(',') });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
