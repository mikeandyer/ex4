import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

async function createCommentWithMeta(world: CustomWorld, userName: string, postAlias: string, content: string, meta: Record<string, string>) {
  const token = world.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const postDbId = world.ids.get(postAlias) ?? postAlias;

  const response = await fetch(`${world.baseUrl}/api/comments`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ post: postDbId, content, meta }),
  });

  world.lastResponse = response;
}

When('用戶 {string} 建立留言，文章為 {string}，內容為 {string}，meta 為 {string}', async function (this: CustomWorld, userName: string, postAlias: string, content: string, metaJson: string) {
  await createCommentWithMeta(this, userName, postAlias, content, JSON.parse(metaJson));
});

When('用戶 {string} 建立留言，文章為 {string}，內容為 {string}，meta 為 \\{{string}: {string}}', async function (this: CustomWorld, userName: string, postAlias: string, content: string, metaKey: string, metaValue: string) {
  await createCommentWithMeta(this, userName, postAlias, content, { [metaKey]: metaValue });
});
