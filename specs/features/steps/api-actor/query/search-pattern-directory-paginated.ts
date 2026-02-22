import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 搜尋佈景模式目錄，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, page: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ page: String(page), per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/pattern-directory-items?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});

When('用戶 {string} 搜尋佈景模式目錄，page 為 {int}', async function (this: CustomWorld, userName: string, page: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ page: String(page) });
  const response = await fetch(`${this.baseUrl}/api/pattern-directory-items?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
