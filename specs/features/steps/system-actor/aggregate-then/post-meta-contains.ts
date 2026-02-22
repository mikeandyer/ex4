import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章 {string} 的 meta 應包含 {string} 為 {string}',
  async function (this: CustomWorld, postIdRef: string, metaKey: string, expectedValue: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const meta = await this.prisma.postMeta.findUnique({
      where: { postId_metaKey: { postId, metaKey } },
    });
    assert.ok(meta, `文章 ${postIdRef} 的 meta 應包含 ${metaKey}`);
    assert.strictEqual(meta.metaValue, expectedValue, `meta ${metaKey} 預期 "${expectedValue}"，實際 "${meta.metaValue}"`);
  },
);
