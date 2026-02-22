import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有小工具 {string}，id_base {string}，sidebar {string}，instance title {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const idBase = param2 ?? 'widget';
  const sidebarId = param3 ?? 'sidebar-1';
  const widgetId = `${sidebarId}-${idBase}-${Date.now()}`;
  await this.prisma.sidebar.upsert({ where: { id: sidebarId }, update: {}, create: { id: sidebarId, name: sidebarId } });
  const widget = await this.prisma.widget.upsert({
    where: { id: widgetId },
    update: { instance: param4 ? JSON.parse(param4) : {} },
    create: { id: widgetId, idBase, sidebarId, instance: param4 ? JSON.parse(param4) : {} },
  });
  this.ids.set(param1, widget.id);

});
