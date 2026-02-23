import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶 {string} 執行更新，first_name {string}，last_name {string}，nickname {string}，url {string}，description {string}，locale {string}',
  async function (this: CustomWorld, userIdRef: string, param2: string, param3: string, param4: string, param5: string, param6: string, param7: string) {
    const service = this.services.updateUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      user_id: this.ids.get(userIdRef) ?? userIdRef,
      first_name: param2,
      last_name: param3,
      nickname: param4,
      url: param5,
      description: param6,
      locale: param7,
    };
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
