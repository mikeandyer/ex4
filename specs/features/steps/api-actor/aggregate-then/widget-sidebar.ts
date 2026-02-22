import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const WIDGET_FIELD_MAP: Record<string, string> = {
  sidebar: 'sidebarId',
  id_base: 'idBase',
  sort_order: 'sortOrder',
};

Then('小工具 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, widgetId: string, field: string, expected: string) {
  const id = this.ids.get(widgetId) ?? widgetId;
  const widget = await this.prisma.widget.findUnique({ where: { id } });
  assert.ok(widget, `找不到小工具 "${widgetId}"`);
  const actualField = WIDGET_FIELD_MAP[field] ?? field;
  assert.strictEqual(String((widget as Record<string, unknown>)[actualField]), expected, `小工具 "${widgetId}" 的 ${field} 應為 "${expected}"`);
});
