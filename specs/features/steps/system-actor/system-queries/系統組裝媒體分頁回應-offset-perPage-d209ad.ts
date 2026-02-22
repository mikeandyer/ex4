import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝媒體分頁回應，offset {int}，perPage {int}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.assembleMediaPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['int'] = param1;
    cmd['int'] = param2;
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
