import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統從外部目錄取得並篩選模式，category {string}',
  async function (this: CustomWorld, param1: string) {
    const service = this.services.getAndFilterPatternsFromDirectory as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { category: param1, memo: this.memo };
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
