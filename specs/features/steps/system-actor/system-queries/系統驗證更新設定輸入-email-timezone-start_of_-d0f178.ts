import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統驗證更新設定輸入，email {string}，timezone {string}，start_of_week {int}，show_on_front {string}，default_comment_status {string}，default_ping_status {string}',
  async function (this: CustomWorld, param1: number, param2: number, param3: number, param4: number, param5: number, param6: number) {
    const service = this.services.validateUpdateSettingsInput as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['email'] = param1;
    cmd['timezone'] = param2;
    cmd['start_of_week'] = param3;
    cmd['show_on_front'] = param4;
    cmd['default_comment_status'] = param5;
    cmd['default_ping_status'] = param6;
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
