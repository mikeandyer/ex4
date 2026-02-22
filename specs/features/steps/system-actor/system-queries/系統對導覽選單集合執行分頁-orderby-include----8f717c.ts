import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對導覽選單集合執行分頁，orderby {string}，include [{string}, {string}, {string}]',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.paginateNavMenuCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['orderby'] = param1;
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
