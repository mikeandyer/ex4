import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對修訂版本集合執行分頁，revisionIds []',
  async function (this: CustomWorld) {
    const service = this.services.paginateRevisionCollection as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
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
