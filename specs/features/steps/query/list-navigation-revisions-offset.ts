import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢導航 {string} 的修訂版本列表，offset 為 {int}', async function (this: CustomWorld, userName: string, navId: string, offset: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const navDbId = this.ids.get(navId) ?? navId;

  const url = new URL(`${this.baseUrl}/api/navigations/${navDbId}/revisions`);
  url.searchParams.set('offset', String(offset));

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});

When('用戶 {string} 查詢導航 {string} 的修訂版本列表，offset 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, navId: string, offset: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const navDbId = this.ids.get(navId) ?? navId;

  const url = new URL(`${this.baseUrl}/api/navigations/${navDbId}/revisions`);
  url.searchParams.set('offset', String(offset));
  url.searchParams.set('per_page', String(perPage));

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
