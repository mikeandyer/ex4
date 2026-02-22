import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證更新用戶權限，targetUserId {string}，requesterId {string}，requesterRole {string}，isMeEndpoint false，requestedRoles [{string}]',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.checkUpdateUserPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['targetUserId'] = param1;
    cmd['requesterId'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['requesterRole'] = param3;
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
