import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對導覽選單集合執行分頁，page {int}，per_page {int}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.paginateNavMenuCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { page: param1, per_page: param2 };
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
