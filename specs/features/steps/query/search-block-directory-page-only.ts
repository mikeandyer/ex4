import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 搜尋區塊目錄，term 為 {string}，page 為 {int}', async function (this: CustomWorld, userName: string, term: string, page: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ term, page: String(page) });
  const response = await fetch(`${this.baseUrl}/api/block-directory-items?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
