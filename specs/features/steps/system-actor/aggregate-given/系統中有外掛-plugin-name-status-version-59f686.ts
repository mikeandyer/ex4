import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有外掛 {string}，plugin {string}，name {string}，status {string}，version {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  const pluginId = param2 ?? param1;
  await this.prisma.plugin.upsert({
    where: { id: pluginId },
    update: { status: param4 ?? 'active', name: param3 ?? pluginId, version: param5 ?? undefined },
    create: { id: pluginId, name: param3 ?? pluginId, status: param4 ?? 'active', version: param5 ?? undefined },
  });
  this.ids.set(param1, pluginId);

});
