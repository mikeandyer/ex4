import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證分類法列表可見性，requester_id {string}，requester_role {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.resolveTaxonomyListVisibility as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requester_id'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requester_role'] = param2;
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
