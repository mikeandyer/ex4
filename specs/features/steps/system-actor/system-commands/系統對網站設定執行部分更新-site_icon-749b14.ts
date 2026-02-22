import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對網站設定執行部分更新，site_icon {int}',
  async function (this: CustomWorld, param1) {
    const service = this.services.patchSiteSettings as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['site_icon'] = param1;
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
