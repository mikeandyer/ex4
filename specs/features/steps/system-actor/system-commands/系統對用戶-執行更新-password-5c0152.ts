import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶 {string} 執行更新，password {string}',
  async function (this: CustomWorld, userIdRef: string, param2: string) {
    const service = this.services.updateUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      user_id: this.ids.get(userIdRef) ?? userIdRef,
      password: param2,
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
