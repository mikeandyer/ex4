import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立區塊記錄，requesterId {string}，title {string}，status {string}，date {string}',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.insertBlockRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['title'] = param2;
    cmd['status'] = param3;
    cmd['date'] = param4;
    try {
      const result = await service.execute(cmd);
      this.lastResult = result;
      this.lastError = null;
      if (result && typeof result === 'object' && 'id' in result) {
        this.ids.set('BLOCK-001', (result as { id: string }).id);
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
