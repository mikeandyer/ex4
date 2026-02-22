import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立選單項目記錄，type {string}，menus {string}，title {string}，url {string}，classes [{string}, {string}]，xfn [{string}]',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.insertNavMenuItemRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['type'] = param1;
    cmd['menus'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['title'] = param3;
    cmd['url'] = param4;
    try {
      const result = await service.execute(cmd);
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
