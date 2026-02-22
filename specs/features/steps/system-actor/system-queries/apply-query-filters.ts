import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統對文章集合套用查詢條件，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    const author = params.author != null ? String(params.author) : undefined;
    const authorExclude = params.author_exclude != null ? String(params.author_exclude) : undefined;
    const categories = Array.isArray(params.categories) ? params.categories : undefined;
    const search = params.search != null ? String(params.search) : undefined;
    const slug = params.slug != null ? String(params.slug) : undefined;
    const sticky = params.sticky === true;
    const visibleStatuses = Array.isArray(params.visibleStatuses) ? params.visibleStatuses : ['publish'];

    const service = this.services.applyQueryFilters as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        author: author ? (this.ids.get(author) ?? author) : undefined,
        authorExclude: authorExclude ? (this.ids.get(authorExclude) ?? authorExclude) : undefined,
        categories: categories?.map((r) => this.ids.get(r) ?? r),
        search,
        slug,
        sticky,
        visibleStatuses,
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
