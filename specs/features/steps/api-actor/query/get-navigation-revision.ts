import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得導航 {string} 的修訂版本 {string}', async function (this: CustomWorld, userName: string, navId: string, revisionId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const navDbId = this.ids.get(navId) ?? navId;
  const revisionDbId = this.ids.get(revisionId) ?? revisionId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/navigations/${navDbId}/revisions/${revisionDbId}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
});
