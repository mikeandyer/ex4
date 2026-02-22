import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝分類分頁回應，categoryIds [{string}, {string}, {string}]，page {int}，per_page {int}，orderby {string}，order {string}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number, param5: number) {
    const service = this.services.assembleCategoryPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['page'] = param1;
    cmd['per_page'] = param2;
    cmd['orderby'] = param3;
    cmd['order'] = param4;
    cmd['context'] = param5 != null && param5 !== '' ? (this.ids.get(String(param5)) ?? param5) : (param5 ?? null);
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
