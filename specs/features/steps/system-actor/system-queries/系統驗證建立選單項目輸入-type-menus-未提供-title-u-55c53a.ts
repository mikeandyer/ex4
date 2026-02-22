import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證建立選單項目輸入，type {string}，menus 未提供，title {string}，url {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.validateCreateNavMenuItemInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['type'] = param1;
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
