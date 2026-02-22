import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

async function updateCommentMeta(world: CustomWorld, userName: string, commentAlias: string, meta: Record<string, string>) {
  const token = world.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const commentDbId = world.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${world.baseUrl}/api/comments/${commentDbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ meta }),
  });

  world.lastResponse = response;
}

When('用戶 {string} 更新留言 {string}，meta 為 {string}', async function (this: CustomWorld, userName: string, commentAlias: string, metaJson: string) {
  await updateCommentMeta(this, userName, commentAlias, JSON.parse(metaJson));
});

When('用戶 {string} 更新留言 {string}，meta 為 \\{{string}: {string}}', async function (this: CustomWorld, userName: string, commentAlias: string, metaKey: string, metaValue: string) {
  await updateCommentMeta(this, userName, commentAlias, { [metaKey]: metaValue });
});
