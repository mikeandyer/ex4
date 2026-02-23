import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對用戶 {string} 執行更新，meta 包含 key {string} value {string}',
  async function (this: CustomWorld, userIdRef: string, param2: string, param3: string) {
    const service = this.services.updateUser as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      user_id: this.ids.get(userIdRef) ?? userIdRef,
      meta: { [param2]: param3 },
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
