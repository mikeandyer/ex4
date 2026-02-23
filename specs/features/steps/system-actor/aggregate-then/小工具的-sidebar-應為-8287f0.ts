import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 sidebar 應為 {string}', async function (this: CustomWorld, expected: string) {
  const r = this.lastResult as { id?: string } | null;
  const widgetId = r?.id;
  if (!widgetId) throw new Error('No widget in lastResult');
  const widget = await this.prisma.widget.findUnique({ where: { id: widgetId } });
  if (!widget) throw new Error(`Widget ${widgetId} not found`);
  const sidebarId = this.ids.get(expected) ?? expected;
  if (widget.sidebarId !== sidebarId) {
    throw new Error(`Expected sidebar to be "${expected}", got "${widget.sidebarId}"`);
  }
});
