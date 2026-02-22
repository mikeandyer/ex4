import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有外掛 {string}，plugin {string}，name {string}，status {string}，version {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  const pluginId = param2 ?? param1;
  await this.prisma.plugin.upsert({
    where: { id: pluginId },
    update: { status: param3 ?? 'active', name: param4 ?? pluginId },
    create: { id: pluginId, name: param4 ?? pluginId, status: param3 ?? 'active' },
  });
  this.ids.set(param1, pluginId);

});
