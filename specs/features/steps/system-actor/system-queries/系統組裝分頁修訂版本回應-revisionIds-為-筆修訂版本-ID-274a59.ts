import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝分頁修訂版本回應，revisionIds 為 {int} 筆修訂版本 ID，offset {int}，per_page {int}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.assemblePaginatedRevisionResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['int'] = param1;
    cmd['int'] = param2;
    cmd['int'] = param3;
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
