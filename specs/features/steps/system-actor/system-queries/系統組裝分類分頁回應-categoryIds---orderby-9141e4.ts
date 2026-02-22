import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝分類分頁回應，categoryIds [{string}, {string}]，orderby {string}，order {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.assembleCategoryPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['orderby'] = param1;
    cmd['order'] = param2;
    cmd['context'] = param3 != null && param3 !== '' ? (this.ids.get(String(param3)) ?? param3) : (param3 ?? null);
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
