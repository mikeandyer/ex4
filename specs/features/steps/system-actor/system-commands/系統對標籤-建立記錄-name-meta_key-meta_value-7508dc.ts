import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對標籤 {string} 建立記錄，name {string}，meta_key {string}，meta_value {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.insertTagRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['name'] = param1;
    cmd['meta_key'] = param2;
    cmd['meta_value'] = param3;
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
