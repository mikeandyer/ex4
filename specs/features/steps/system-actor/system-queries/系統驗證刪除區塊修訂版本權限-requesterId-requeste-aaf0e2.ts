import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證刪除區塊修訂版本權限，requesterId ，requesterRole {string}，parentBlockId {string}，parentBlockAuthor {string}，revisionId {string}，force true',
  async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
    const service = this.services.checkDeleteBlockRevisionPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterRole'] = param1;
    cmd['parentBlockId'] = param2;
    cmd['parentBlockAuthor'] = param3;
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
