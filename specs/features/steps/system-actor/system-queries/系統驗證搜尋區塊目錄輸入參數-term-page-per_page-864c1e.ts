import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證搜尋區塊目錄輸入參數，term {string}，page {int}，per_page {int}',
  async function (this: CustomWorld, param1: string, param2: number, param3: number) {
    const service = this.services.validateBlockDirectorySearchInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['term'] = param1;
    cmd['page'] = param2;
    cmd['per_page'] = param3;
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
