import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢修訂版本 {string}，parentPostId {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.queryRevision as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['parentPostId'] = param1;
    cmd['context'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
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
