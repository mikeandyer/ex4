import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶 {string} 執行更新，first_name {string}，last_name {string}，nickname {string}，url {string}，description {string}，locale {string}',
  async function (this: CustomWorld, param1, param2, param3, param4, param5, param6) {
    const service = this.services.updateUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['first_name'] = param1;
    cmd['last_name'] = param2;
    cmd['nickname'] = param3;
    cmd['url'] = param4;
    cmd['description'] = param5;
    cmd['locale'] = param6;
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
