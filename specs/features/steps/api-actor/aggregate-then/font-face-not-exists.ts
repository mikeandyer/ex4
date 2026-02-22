import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 系統中應不存在字型面 {string}
 * @description 驗證資料庫中指定的字型面已被刪除
 * @example
 *   Then 系統中應不存在字型面 "FC-001"
 */
Then('系統中應不存在字型面 {string}', async function (this: CustomWorld, fontFaceAlias: string) {
  const realId = this.ids.get(fontFaceAlias) ?? fontFaceAlias;
  const fontFace = await this.prisma.fontFace.findUnique({ where: { id: realId } });
  assert.strictEqual(fontFace, null, `字型面 ${fontFaceAlias} 應已被刪除但仍存在`);
});
