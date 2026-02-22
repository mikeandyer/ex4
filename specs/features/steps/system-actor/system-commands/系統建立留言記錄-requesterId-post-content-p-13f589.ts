import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立留言記錄，requesterId {string}，post {string}，content {string}，parent {string}',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.insertCommentRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['requesterId'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['post'] = param2 != null && param2 !== '' ? (this.ids.get(String(param2)) ?? param2) : (param2 ?? null);
    cmd['content'] = param3;
    cmd['parent'] = param4 != null && param4 !== '' ? (this.ids.get(String(param4)) ?? param4) : (param4 ?? null);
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
