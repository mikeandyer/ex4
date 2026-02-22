import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統解析佈景主題列表可見範圍，requester_role {string}，requested_status {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.resolveThemeListVisibility as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requester_role'] = param1;
    cmd['requested_status'] = param2;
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
