import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統對留言 {string} 執行部分更新，content {string}，status {string}',
  async function (this: CustomWorld, commentIdRef: string, param2: string, param3: string) {
    const service = this.services.patchComment as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      comment_id: this.ids.get(commentIdRef) ?? commentIdRef,
      content: param2,
      status: param3,
    };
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
