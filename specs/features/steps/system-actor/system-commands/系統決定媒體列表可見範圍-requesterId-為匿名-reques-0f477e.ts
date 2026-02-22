import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統決定媒體列表可見範圍，requesterId 為匿名，requesterRole 為匿名，requestedStatus {string}',
  async function (this: CustomWorld, param1) {
    const service = this.services.resolveMediaListVisibility as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requestedStatus'] = param1;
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
