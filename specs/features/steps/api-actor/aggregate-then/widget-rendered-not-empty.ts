import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('小工具 {string} 的 {word} 不為空', async function (this: CustomWorld, widgetId: string, field: string) {
  const id = this.ids.get(widgetId) ?? widgetId;
  const widget = await this.prisma.widget.findUnique({ where: { id } });
  assert.ok(widget, `找不到小工具 "${widgetId}"`);
  let value = (widget as Record<string, unknown>)[field];
  // Some fields (e.g. "rendered") are computed by the API and not stored in DB; fall back to queryResult
  if (value === null || value === undefined) {
    const apiResult = this.queryResult as Record<string, unknown> | null;
    if (apiResult) value = apiResult[field];
  }
  assert.ok(value !== null && value !== undefined && value !== '', `小工具 "${widgetId}" 的 ${field} 不應為空`);
});
