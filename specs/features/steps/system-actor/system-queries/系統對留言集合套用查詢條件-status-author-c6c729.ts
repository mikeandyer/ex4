import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對留言集合套用查詢條件，status {string}，author {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.applyCommentQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      status: param1,
      author: this.ids.get(param2) ?? param2,
    };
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
