import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統對用戶集合套用查詢篩選，include [{string}, {string}]',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.applyUserQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      include: [this.ids.get(param1) ?? param1, this.ids.get(param2) ?? param2],
      memo: this.memo,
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
