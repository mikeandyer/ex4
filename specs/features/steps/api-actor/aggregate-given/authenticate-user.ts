import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const roleMap: Record<string, string> = {
  '管理員': 'ADMINISTRATOR',
  '編輯': 'EDITOR',
  '作者': 'AUTHOR',
  '投稿者': 'CONTRIBUTOR',
  '訂閱者': 'SUBSCRIBER',
};

Given('用戶 {string} 認證成功，角色為 {string}', async function (this: CustomWorld, userName: string, role: string) {
  const dbRole = roleMap[role] ?? role;

  const user = await this.prisma.user.upsert({
    where: { username: userName },
    update: { roles: [dbRole] },
    create: {
      username: userName,
      email: `${userName.toLowerCase()}.auth@test.com`,
      slug: `${userName.toLowerCase()}.auth`,
      displayName: userName,
      passwordHash: 'hashed_password_placeholder',
      roles: [dbRole],
    },
  });

  this.ids.set(userName, user.id);
  this.memo.set(`${userName}_id`, user.id);
  this.memo.set('currentUserId', user.id);

  const token = this.jwtHelper.generateToken(user.id, dbRole);
  this.memo.set(`${userName}_token`, token);
});
