import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('小工具的 instance 不為空', async function (this: CustomWorld) {
  const r = this.lastResult as { id?: string } | null;
  const widgetId = r?.id;
  if (!widgetId) throw new Error('No widget in lastResult');
  const widget = await this.prisma.widget.findUnique({ where: { id: widgetId } });
  if (!widget) throw new Error(`Widget ${widgetId} not found`);
  if (widget.instance == null) throw new Error(`小工具的 instance 為空`);
});
