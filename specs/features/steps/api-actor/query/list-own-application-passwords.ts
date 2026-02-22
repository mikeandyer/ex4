import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

async function listOwnApplicationPasswords(world: CustomWorld, userName: string) {
  const token = world.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${world.baseUrl}/api/users/me/application-passwords`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  world.lastResponse = response;
  if (response.ok) {
    world.queryResult = await response.clone().json();
  }
}

When('用戶 {string} 查詢自己的應用程式密碼列表', async function (this: CustomWorld, userName: string) {
  await listOwnApplicationPasswords(this, userName);
});

When('用戶 {string} 查詢自己的應用程式密碼清單', async function (this: CustomWorld, userName: string) {
  await listOwnApplicationPasswords(this, userName);
});
