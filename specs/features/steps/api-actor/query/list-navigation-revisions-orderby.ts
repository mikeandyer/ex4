import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢導航 {string} 的修訂版本列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, userName: string, navId: string, orderby: string, order: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const navDbId = this.ids.get(navId) ?? navId;

  const url = new URL(`${this.baseUrl}/api/navigations/${navDbId}/revisions`);
  url.searchParams.set('orderby', orderby);
  url.searchParams.set('order', order);

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
