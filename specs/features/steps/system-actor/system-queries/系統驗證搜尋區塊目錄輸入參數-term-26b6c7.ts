import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋區塊目錄輸入參數，term {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.validateBlockDirectorySearchInput as { execute(cmd: unknown): Promise<unknown> };
    try {
      const result = await service.execute({ term: param1 });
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
