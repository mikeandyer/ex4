import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統為選單項目 {string} 建立自動儲存，requesterId {string}，title {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.createNavMenuItemAutosave as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['navMenuItemId'] = this.ids.get(String(param1)) ?? param1;
    cmd['requesterId'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['title'] = param3;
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
