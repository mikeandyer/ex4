import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋區塊目錄輸入參數，term ，page {int}，per_page {int}',
  async function (this: CustomWorld, param1: number, param2: number) {
    const service = this.services.validateBlockDirectorySearchInput as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({ term: '', page: param1, per_page: param2 });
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
