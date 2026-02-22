import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，搜尋 {string}', async function (this: CustomWorld, searchTerm: string) {
  const params = new URLSearchParams({ search: searchTerm });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，搜尋 {string}，search_columns 為 {string}', async function (this: CustomWorld, searchTerm: string, columnsJson: string) {
  const columns: string[] = JSON.parse(columnsJson);
  const params = new URLSearchParams({ search: searchTerm });
  for (const col of columns) {
    params.append('search_columns[]', col);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，搜尋 {string}，排序為 {string}', async function (this: CustomWorld, searchTerm: string, orderby: string) {
  const params = new URLSearchParams({ search: searchTerm, orderby });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When(/^未認證用戶查詢頁面列表，搜尋 "([^"]+)"，search_columns 為 (\[.+\])$/, async function (this: CustomWorld, searchTerm: string, columnsJson: string) {
  const columns: string[] = JSON.parse(columnsJson);
  const params = new URLSearchParams({ search: searchTerm });
  for (const col of columns) {
    params.append('search_columns[]', col);
  }
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
