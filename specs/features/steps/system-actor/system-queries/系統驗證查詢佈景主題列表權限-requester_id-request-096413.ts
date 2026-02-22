import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證查詢佈景主題列表權限，requester_id {string}，requester_role {string}，requested_status {string}',
  async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const service = this.services.checkQueryThemeListPermissions as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requester_id'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['requester_role'] = param2;
    cmd['requested_status'] = param3;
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
