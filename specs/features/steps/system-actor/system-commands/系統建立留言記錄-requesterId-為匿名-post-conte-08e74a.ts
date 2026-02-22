import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統建立留言記錄，requesterId 為匿名，post {string}，content {string}，author_name {string}，author_email {string}',
  async function (this: CustomWorld, param1, param2, param3, param4) {
    const service = this.services.insertCommentRecord as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {};
    cmd['post'] = param1 != null && param1 !== '' ? (this.ids.get(String(param1)) ?? param1) : (param1 ?? null);
    cmd['content'] = param2;
    cmd['author_name'] = param3;
    cmd['author_email'] = param4;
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
