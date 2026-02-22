import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶執行建立，username {string}，email {string}，password {string}，meta 包含 key {string} value {string}',
  async function (this: CustomWorld, param1, param2, param3, param4, param5) {
    const service = this.services.createUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['username'] = param1;
    cmd['email'] = param2;
    cmd['password'] = param3;
    cmd['key'] = param4;
    cmd['value'] = param5;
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
