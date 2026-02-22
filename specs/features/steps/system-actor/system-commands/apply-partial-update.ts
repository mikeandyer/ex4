import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(
  /^系統對文章 "([^"]+)" 執行部分更新，title "([^"]+)"$/,
  async function (this: CustomWorld, postIdRef: string, title: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;

    const service = this.services.applyPartialUpdate as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({ postId, title });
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
