import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證用戶 {string} 的 context 權限，requesterId {string}，requesterRole {string}，context {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.checkUserContextPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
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
