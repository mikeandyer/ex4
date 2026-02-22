import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對區塊修訂版本套用查詢篩選，parentBlockId {string}，exclude {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.applyBlockRevisionQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['parentBlockId'] = param1;
    cmd['exclude'] = param2;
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
