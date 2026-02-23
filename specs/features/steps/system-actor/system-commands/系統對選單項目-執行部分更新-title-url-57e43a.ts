import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對選單項目 {string} 執行部分更新，title {string}，url {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.patchNavMenuItem as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['navMenuItemId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['title'] = param2;
    cmd['url'] = param3;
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
