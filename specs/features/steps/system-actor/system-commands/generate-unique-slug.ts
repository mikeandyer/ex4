import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統為文章 "([^"]+)" 生成唯一 slug，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const title = params.title != null ? String(params.title) : 'Post';
    const slug = params.slug != null ? String(params.slug) : undefined;

    const service = this.services.generateUniqueSlug as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({ postId, title, slug });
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
