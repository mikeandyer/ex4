import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對用戶集合執行分頁組裝，per_page {int}，page {int}，orderby {string}，order {string}，context {string}，include [{string}, {string}, {string}]',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number, param5: number) {
    const service = this.services.assembleUserPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['per_page'] = param1;
    cmd['page'] = param2;
    cmd['orderby'] = param3;
    cmd['order'] = param4;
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
