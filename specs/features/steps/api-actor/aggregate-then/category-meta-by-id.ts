import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Then-Handler — 驗證指定分類在 DB 中的 meta
Then(/^分類 "([^"]*)" 的 meta 應包含 "([^"]*)" 為 "([^"]*)"$/, async function (this: CustomWorld, catId: string, metaKey: string, metaValue: string) {
  const realId = this.ids.get(catId) ?? catId;
  const meta = await this.prisma.termMeta.findFirst({
    where: { termId: realId, metaKey },
  });
  assert.ok(meta, `meta "${metaKey}" 不存在`);
  assert.strictEqual(meta.metaValue, metaValue);
});
