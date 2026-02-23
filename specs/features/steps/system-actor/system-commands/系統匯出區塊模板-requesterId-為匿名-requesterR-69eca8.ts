import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統匯出區塊模板，requesterId 為匿名，requesterRole {string}',
  async function (this: CustomWorld, param1) {
    const service = this.services.exportSiteTemplates as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = null;
    cmd['requesterRole'] = param1;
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
