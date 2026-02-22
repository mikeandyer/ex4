import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋輸入，search {string}，type {string}，subtype {string}，per_page {int}，page {int}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number, param5: number, param6: number) {
    const service = this.services.validateSearchInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['search'] = param1;
    cmd['type'] = param2;
    cmd['subtype'] = param3;
    cmd['per_page'] = param4;
    cmd['page'] = param5;
    cmd['context'] = param6 != null && param6 !== '' ? (this.ids.get(String(param6)) ?? param6) : (param6 ?? null);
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
