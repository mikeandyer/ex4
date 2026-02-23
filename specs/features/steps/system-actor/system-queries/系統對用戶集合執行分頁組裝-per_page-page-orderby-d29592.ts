import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對用戶集合執行分頁組裝，per_page {int}，page {int}，orderby {string}，order {string}，context {string}，include [{string}, {string}, {string}]',
  async function (this: CustomWorld, param1: number, param2: number, param3: string, param4: string, param5: string, param6: string, param7: string, param8: string) {
    const service = this.services.assembleUserPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      per_page: param1,
      page: param2,
      orderby: param3,
      order: param4,
      context: param5,
      include: [this.ids.get(param6) ?? param6, this.ids.get(param7) ?? param7, this.ids.get(param8) ?? param8],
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
