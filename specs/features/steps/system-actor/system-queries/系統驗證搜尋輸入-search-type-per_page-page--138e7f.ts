import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋輸入，search {string}，type {string}，per_page {int}，page {int}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: number, param4: number, param5: string) {
    const service = this.services.validateSearchInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['search'] = param1;
    cmd['type'] = param2;
    cmd['per_page'] = param3;
    cmd['page'] = param4;
    cmd['context'] = param5 != null && param5 !== '' ? (this.ids.get(String(param5)) ?? param5) : (param5 ?? null);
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
