import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶執行建立，username {string}，email {string}，password {string}，roles [{string}]',
  async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
    const service = this.services.createUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      username: param1,
      email: param2,
      password: param3,
      roles: [param4],
    };
    try {
      const result = await service.execute(cmd);
      this.lastResult = result;
      this.lastError = null;
      if (result && typeof result === 'object' && 'id' in result && 'username' in result) {
        this.ids.set((result as { username: string }).username, (result as { id: string }).id);
      }
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
