import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在小工具 {string}', async function (this: CustomWorld, widgetId: string) {
  const id = this.ids.get(widgetId) ?? widgetId;
  const widget = await this.prisma.widget.findUnique({ where: { id } });
  assert.strictEqual(widget, null, `小工具 "${widgetId}" 不應存在於資料庫中`);
});
