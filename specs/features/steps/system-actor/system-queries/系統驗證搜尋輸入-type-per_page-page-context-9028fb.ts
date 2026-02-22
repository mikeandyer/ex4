import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋輸入，type {string}，per_page {int}，page {int}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number) {
    const service = this.services.validateSearchInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['type'] = param1;
    cmd['per_page'] = param2;
    cmd['page'] = param3;
    cmd['context'] = param4 != null && param4 !== '' ? (this.ids.get(String(param4)) ?? param4) : (param4 ?? null);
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
