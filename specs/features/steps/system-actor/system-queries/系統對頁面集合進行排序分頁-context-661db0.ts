import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對頁面集合進行排序分頁，context {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.sortAndPaginatePageCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['context'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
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
