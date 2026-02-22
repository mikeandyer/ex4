import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝媒體分頁回應，perPage {int}，page {int}，orderby {string}，order {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number) {
    const service = this.services.assembleMediaPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['perPage'] = param1;
    cmd['page'] = param2;
    cmd['orderby'] = param3;
    cmd['order'] = param4;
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
