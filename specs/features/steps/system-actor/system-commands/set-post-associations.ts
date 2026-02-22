import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統為文章 "([^"]+)" 設定關聯，(.*)$/,
  async function (this: CustomWorld, postIdRef: string, paramsStr: string) {
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const params = parsePostParams(paramsStr);

    const categoryIds = Array.isArray(params.categories)
      ? params.categories.map((r) => this.ids.get(r) ?? r)
      : undefined;
    const tagIds = Array.isArray(params.tags) ? params.tags.map((r) => this.ids.get(r) ?? r) : undefined;
    let meta: Record<string, string> | undefined;
    const metaMatch = paramsStr.match(/meta\s*\{([^}]+)\}/);
    if (metaMatch) {
      try {
        meta = JSON.parse(`{${metaMatch[1]}}`) as Record<string, string>;
      } catch {
        meta = undefined;
      }
    }
    let featuredMedia: string | number | undefined;
    if (params.featured_media != null) {
      featuredMedia = typeof params.featured_media === 'number' ? params.featured_media : String(params.featured_media);
      if (typeof featuredMedia === 'string' && this.ids.has(featuredMedia)) {
        featuredMedia = this.ids.get(featuredMedia) ?? featuredMedia;
      }
    }

    const service = this.services.setPostAssociations as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postId,
        featuredMediaId: featuredMedia,
        categoryIds,
        tagIds,
        meta,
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
