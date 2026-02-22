import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對模板組件 {string} 建立記錄，requester_id {string}，slug {string}，area {string}，status {string}',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.insertTemplatePartRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requester_id'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['slug'] = param2;
    cmd['area'] = param3;
    cmd['status'] = param4;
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
