import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證刪除導航修訂版本權限，requesterId {string}，requesterRole {string}，parentId {string}，revisionId {string}，force false',
  async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
    const service = this.services.checkDeleteNavigationRevisionPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['parentId'] = param3 != null && param3 !== '' ? (this.ids.get(String(param3)) ?? param3) : (param3 ?? null);
    cmd['revisionId'] = param4;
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
