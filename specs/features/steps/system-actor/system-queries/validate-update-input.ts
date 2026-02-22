import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統驗證更新文章 "([^"]+)" 的輸入，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const format = params.format != null ? String(params.format) : undefined;
    const categories = Array.isArray(params.categories) ? params.categories.map((r) => this.ids.get(r) ?? r) : undefined;
    const tags = Array.isArray(params.tags) ? params.tags.map((r) => this.ids.get(r) ?? r) : undefined;

    const service = this.services.validateUpdateInput as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        format,
        categories,
        tags,
      });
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
