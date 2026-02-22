import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除用戶 {string} 的所有應用程式密碼', async function (this: CustomWorld, targetUserId: string) {
  const dbId = this.ids.get(targetUserId) ?? targetUserId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
