import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, metaValue: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: id, metaKey } },
  });
  assert.ok(meta, `頁面沒有 meta key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, metaValue, `meta["${metaKey}"] 應為 '${metaValue}'，實際為 '${meta.metaValue}'`);
});

Then('頁面 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, pageId: string, metaKey: string, metaValue: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbPageId, metaKey } },
  });
  assert.ok(meta, `頁面 '${pageId}' 沒有 meta key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, metaValue, `頁面 '${pageId}' meta["${metaKey}"] 應為 '${metaValue}'，實際為 '${meta.metaValue}'`);
});
