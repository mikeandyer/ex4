import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，after 為 {string}', async function (this: CustomWorld, after: string) {
  const params = new URLSearchParams({ after });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，before 為 {string}', async function (this: CustomWorld, before: string) {
  const params = new URLSearchParams({ before });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，after 為 {string}，before 為 {string}', async function (this: CustomWorld, after: string, before: string) {
  const params = new URLSearchParams({ after, before });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('未認證用戶查詢頁面列表，modified_after 為 {string}', async function (this: CustomWorld, modifiedAfter: string) {
  const params = new URLSearchParams({ modified_after: modifiedAfter });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
