import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證文章狀態存取權限，requesterId {string}，requesterRole {string}，statusSlug {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
    const service = this.services.checkPostStatusAccessPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['statusSlug'] = param3;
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
