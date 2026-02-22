import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統組裝分頁標籤回應，tagIds [{string},{string},{string},{string}]，page {int}，per_page {int}，offset {int}，context {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number) {
    const service = this.services.assemblePaginatedTagResponse as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['page'] = param1;
    cmd['per_page'] = param2;
    cmd['offset'] = param3;
    cmd['context'] = param4 != null && param4 !== '' ? (this.ids.get(String(param4)) ?? param4) : (param4 ?? null);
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
