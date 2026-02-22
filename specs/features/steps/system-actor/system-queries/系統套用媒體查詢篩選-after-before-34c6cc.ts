import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統套用媒體查詢篩選，after {string}，before {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.applyMediaQueryFilters as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['after'] = param1;
    cmd['before'] = param2;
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
