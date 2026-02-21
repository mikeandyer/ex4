import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('小工具 {string} 的 {word} 不為空', async function (this: CustomWorld, widgetId: string, field: string) {
  const id = this.ids.get(widgetId) ?? widgetId;
  const widget = await this.prisma.widget.findUnique({ where: { id } });
  assert.ok(widget, `找不到小工具 "${widgetId}"`);
  const value = (widget as Record<string, unknown>)[field];
  assert.ok(value !== null && value !== undefined && value !== '', `小工具 "${widgetId}" 的 ${field} 不應為空`);
});
