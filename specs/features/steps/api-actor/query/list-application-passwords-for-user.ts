import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢用戶 {string} 的應用程式密碼列表', async function (this: CustomWorld, userName: string, targetUserId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  // targetUserId can be a mapped ID (e.g. "USER-01") or a raw user ID
  const dbId = this.ids.get(targetUserId) ?? targetUserId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
