import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢用戶 {string} 的存取權限，requesterId {string}，requesterRole {string}，isMeEndpoint false',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.queryUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['userId'] = this.ids.get(param1) ?? param1;
    cmd['requesterId'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['requesterRole'] = param3;
    cmd['isMeEndpoint'] = false;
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
