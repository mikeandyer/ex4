import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 instance title 應為 {string}', async function (this: CustomWorld, expected: string) {
  const r = this.lastResult as { id?: string } | null;
  const widgetId = r?.id;
  if (!widgetId) throw new Error('No widget in lastResult');
  const widget = await this.prisma.widget.findUnique({ where: { id: widgetId } });
  if (!widget) throw new Error(`Widget ${widgetId} not found`);
  const inst = widget.instance as Record<string, unknown> | null;
  const val = inst?.title;
  if (String(val) !== expected) {
    throw new Error(`Expected instance title to be "${expected}", got "${val}"`);
  }
});
