import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對 Media 建立記錄，file {string}，requesterId {string}，post {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.insertMediaRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['file'] = param1;
    cmd['requesterId'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['post'] = param3 != null && param3 !== '' ? (this.ids.get(String(param3)) ?? param3) : (param3 ?? null);
    try {
      const result = await service.execute(cmd);
      this.lastResult = result;
      this.lastError = null;
      if (result && typeof result === 'object' && 'id' in result) {
        this.ids.set('MEDIA-NEW', (result as { id: string }).id);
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
