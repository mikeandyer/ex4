import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對文章 {string} 的修訂版本套用查詢條件，search {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.applyPostRevisionQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['search'] = param1;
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
