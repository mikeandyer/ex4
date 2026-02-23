import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統更新媒體 {string} 的中繼資料，meta key {string} value {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.updateMedia as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['mediaId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['key'] = param2;
    cmd['value'] = param3;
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
