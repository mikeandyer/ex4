import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對用戶集合執行分頁組裝，per_page {int}，page {int}，offset {int}，orderby {string}，order {string}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: string, param5: string, param6: string) {
    const service = this.services.assembleUserPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      per_page: param1,
      page: param2,
      offset: param3,
      orderby: param4,
      order: param5,
      context: param6,
      memo: this.memo,
    };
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
