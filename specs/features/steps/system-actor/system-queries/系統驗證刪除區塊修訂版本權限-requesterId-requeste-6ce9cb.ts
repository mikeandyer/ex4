import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證刪除區塊修訂版本權限，requesterId {string}，requesterRole {string}，parentBlockId {string}，parentBlockAuthor {string}，revisionId {string}，force false',
  async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
    const service = this.services.checkDeleteBlockRevisionPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['parentBlockId'] = param3;
    cmd['parentBlockAuthor'] = param4;
    cmd['revisionId'] = param5;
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
