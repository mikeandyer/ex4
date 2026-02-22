import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證刪除區塊修訂版本權限，requesterId 為匿名，requesterRole 為匿名，parentBlockId {string}，parentBlockAuthor {string}，revisionId {string}，force true',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.checkDeleteBlockRevisionPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['parentBlockId'] = param1;
    cmd['parentBlockAuthor'] = param2;
    cmd['revisionId'] = param3;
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
