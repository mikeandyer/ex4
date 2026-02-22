import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得導航 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, navId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const navDbId = this.ids.get(navId) ?? navId;

  const url = new URL(`${this.baseUrl}/api/navigations/${navDbId}`);
  url.searchParams.set('context', context);

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
