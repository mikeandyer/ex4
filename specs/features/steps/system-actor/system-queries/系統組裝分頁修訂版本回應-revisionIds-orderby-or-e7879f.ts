import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝分頁修訂版本回應，revisionIds {string}，orderby {string}，order {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.assemblePaginatedRevisionResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['revisionIds'] = param1;
    cmd['orderby'] = param2;
    cmd['order'] = param3;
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
