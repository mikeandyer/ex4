import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶執行建立，username {string}，email {string}，password {string}，name {string}，first_name {string}，last_name {string}，nickname {string}，url {string}，description {string}，locale {string}',
  async function (this: CustomWorld, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
    const service = this.services.createUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['username'] = param1;
    cmd['email'] = param2;
    cmd['password'] = param3;
    cmd['name'] = param4;
    cmd['first_name'] = param5;
    cmd['last_name'] = param6;
    cmd['nickname'] = param7;
    cmd['url'] = param8;
    cmd['description'] = param9;
    cmd['locale'] = param10;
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
