import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統更新文章 "([^"]+)" 的關聯，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const format = params.format != null ? String(params.format) : undefined;
    const categories = Array.isArray(params.categories) ? params.categories : undefined;
    const sticky = params.sticky === true || params.sticky === false ? params.sticky : undefined;
    let featuredMedia: string | number | undefined;
    if (params.featured_media != null) {
      featuredMedia = typeof params.featured_media === 'number' ? params.featured_media : String(params.featured_media);
      if (typeof featuredMedia === 'string' && this.ids.has(featuredMedia)) {
        featuredMedia = this.ids.get(featuredMedia) ?? featuredMedia;
      }
    }

    const service = this.services.updatePostAssociations as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        format,
        featuredMedia,
        categories,
        sticky,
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
