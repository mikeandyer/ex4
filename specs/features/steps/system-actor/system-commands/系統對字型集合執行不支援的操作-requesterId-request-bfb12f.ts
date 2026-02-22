import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對字型集合執行不支援的操作，requesterId {string}，requesterRole {string}，operation {string}',
  async function (this: CustomWorld, param1, param2, param3) {
    const service = this.services.executeCommand as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requesterRole'] = param2;
    cmd['operation'] = param3;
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
