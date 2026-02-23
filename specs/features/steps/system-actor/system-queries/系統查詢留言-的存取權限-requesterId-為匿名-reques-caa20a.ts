import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  '系統查詢留言 {string} 的存取權限，requesterId 為匿名，requesterRole 為匿名，context {string}',
  async function (this: CustomWorld, param1: string, param2: string) {
    const service = this.services.queryComment as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      commentId: this.ids.get(param1) ?? param1,
      requesterId: null,
      requesterRole: null,
      context: param2,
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
