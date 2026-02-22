import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對頁面集合進行排序分頁，per_page {int}，offset {int}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.sortAndPaginatePageCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['int'] = param1;
    cmd['int'] = param2;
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
