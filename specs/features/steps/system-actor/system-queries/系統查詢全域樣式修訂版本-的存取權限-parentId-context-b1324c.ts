import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢全域樣式修訂版本 {string} 的存取權限，parentId {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.queryGlobalStyles as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['parentId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['context'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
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
