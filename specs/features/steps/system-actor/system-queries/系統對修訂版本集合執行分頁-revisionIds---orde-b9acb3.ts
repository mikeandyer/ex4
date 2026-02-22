import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對修訂版本集合執行分頁，revisionIds [{string}, {string}]，orderby {string}，order {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.paginateRevisionCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['orderby'] = param1;
    cmd['order'] = param2;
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
