import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢選單項目 {string} 的修訂版本列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, itemId: string, page: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const itemDbId = this.ids.get(itemId) ?? itemId;

  const url = new URL(`${this.baseUrl}/api/nav-menu-items/${itemDbId}/revisions`);
  url.searchParams.set('page', String(page));
  url.searchParams.set('per_page', String(perPage));

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
