import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋，關鍵字為 {string}，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, keyword: string, page: number, perPage: number) {
  const params = new URLSearchParams({
    search: keyword,
    page: String(page),
    per_page: String(perPage),
  });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});

When('未認證用戶搜尋，關鍵字為 {string}，per_page 為 {int}', async function (this: CustomWorld, keyword: string, perPage: number) {
  const params = new URLSearchParams({
    search: keyword,
    per_page: String(perPage),
  });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});

When('未認證用戶搜尋，關鍵字為 {string}，page 為 {int}', async function (this: CustomWorld, keyword: string, page: number) {
  const params = new URLSearchParams({
    search: keyword,
    page: String(page),
  });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});
