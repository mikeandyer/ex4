import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對選單項目 {string} 的修訂版本套用查詢條件，page {int}，per_page {int}',
  async function (this: CustomWorld, param1: number, param2: number) {
    const service = this.services.applyNavMenuItemQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['page'] = param1;
    cmd['per_page'] = param2;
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
