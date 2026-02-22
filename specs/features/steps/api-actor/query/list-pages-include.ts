import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，include 為 {string}', async function (this: CustomWorld, includeJson: string) {
  const ids: string[] = JSON.parse(includeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams();
  for (const dbId of dbIds) {
    params.append('include[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，exclude 為 {string}', async function (this: CustomWorld, excludeJson: string) {
  const ids: string[] = JSON.parse(excludeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams();
  for (const dbId of dbIds) {
    params.append('exclude[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，include 為 {string}，排序為 {string}', async function (this: CustomWorld, includeJson: string, orderby: string) {
  const ids: string[] = JSON.parse(includeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams({ orderby });
  for (const dbId of dbIds) {
    params.append('include[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When(/^未認證用戶查詢頁面列表，include 為 (\[.+\])$/, async function (this: CustomWorld, includeJson: string) {
  const ids: string[] = JSON.parse(includeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams();
  for (const dbId of dbIds) {
    params.append('include[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});

When(/^未認證用戶查詢頁面列表，exclude 為 (\[.+\])$/, async function (this: CustomWorld, excludeJson: string) {
  const ids: string[] = JSON.parse(excludeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams();
  for (const dbId of dbIds) {
    params.append('exclude[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});

When(/^未認證用戶查詢頁面列表，include 為 (\[.+\])，排序為 "([^"]+)"$/, async function (this: CustomWorld, includeJson: string, orderby: string) {
  const ids: string[] = JSON.parse(includeJson);
  const dbIds = ids.map(id => this.ids.get(id) ?? id);
  const params = new URLSearchParams({ orderby });
  for (const dbId of dbIds) {
    params.append('include[]', dbId);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
