import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對留言集合套用查詢條件，status {string}，parent {int}',
  async function (this: CustomWorld, param1: number, param2: number) {
    const service = this.services.applyCommentQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['status'] = param1;
    cmd['parent'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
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
