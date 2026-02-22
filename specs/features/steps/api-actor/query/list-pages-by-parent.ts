import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，parent 為 {string}', async function (this: CustomWorld, parentJson: string) {
  const parents: Array<string | number> = JSON.parse(parentJson);
  const params = new URLSearchParams();
  for (const p of parents) {
    if (typeof p === 'number' && p === 0) {
      params.append('parent[]', '0');
    } else {
      const dbId = this.ids.get(String(p)) ?? String(p);
      params.append('parent[]', dbId);
    }
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，parent_exclude 為 {string}', async function (this: CustomWorld, parentJson: string) {
  const parents: string[] = JSON.parse(parentJson);
  const params = new URLSearchParams();
  for (const p of parents) {
    const dbId = this.ids.get(p) ?? p;
    params.append('parent_exclude[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When(/^未認證用戶查詢頁面列表，parent 為 (\[.+\])$/, async function (this: CustomWorld, parentJson: string) {
  const parents: Array<string | number> = JSON.parse(parentJson);
  const params = new URLSearchParams();
  for (const p of parents) {
    if (p === 0 || p === '0') {
      params.append('parent[]', '0');
    } else {
      const dbId = this.ids.get(String(p)) ?? String(p);
      params.append('parent[]', dbId);
    }
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});

When(/^未認證用戶查詢頁面列表，parent_exclude 為 (\[.+\])$/, async function (this: CustomWorld, parentJson: string) {
  const parents: string[] = JSON.parse(parentJson);
  const params = new URLSearchParams();
  for (const p of parents) {
    const dbId = this.ids.get(p) ?? p;
    params.append('parent_exclude[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
