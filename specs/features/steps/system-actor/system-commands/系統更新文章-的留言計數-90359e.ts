import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


When(
  '系統更新文章 {string} 的留言計數',
  async function (this: CustomWorld, postIdRef: string) {
    const service = this.services.updatePost as { execute(cmd: unknown): Promise<unknown> };
    const cmd: Record<string, unknown> = {
      post_id: postIdRef != null && postIdRef !== '' ? (this.ids.get(String(postIdRef)) ?? postIdRef) : (postIdRef ?? null),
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
