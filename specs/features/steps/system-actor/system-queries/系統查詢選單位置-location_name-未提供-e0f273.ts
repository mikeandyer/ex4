import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢選單位置，location_name 未提供',
  async function (this: CustomWorld) {
    const service = this.services.queryMenuLocation as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = { location_name: '' };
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
