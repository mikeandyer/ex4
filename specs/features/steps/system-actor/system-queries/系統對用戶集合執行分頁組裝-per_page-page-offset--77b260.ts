import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對用戶集合執行分頁組裝，per_page {int}，page {int}，offset {int}，orderby {string}，order {string}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number, param5: number, param6: number) {
    const service = this.services.assembleUserPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['per_page'] = param1;
    cmd['page'] = param2;
    cmd['offset'] = param3;
    cmd['orderby'] = param4;
    cmd['order'] = param5;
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
