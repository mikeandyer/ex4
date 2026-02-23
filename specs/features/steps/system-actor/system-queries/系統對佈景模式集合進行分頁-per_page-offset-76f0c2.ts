import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對佈景模式集合進行分頁，per_page {int}，offset {int}',
  async function (this: CustomWorld, param1: number, param2: number) {
    const service = this.services.paginatePatternCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { per_page: param1, offset: param2, memo: this.memo };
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
