import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePageParams } from '../helpers/parse-params';

When(
  /^系統對頁面集合套用查詢條件(?:，(.*))?$/,
  async function (this: CustomWorld, paramsStr?: string) {
    const params = paramsStr ? parsePageParams(paramsStr) : {};

    const author = params.author != null ? String(params.author) : undefined;
    const authorExclude = params.author_exclude != null ? String(params.author_exclude) : undefined;
    const after = params.after != null ? String(params.after) : undefined;
    const search = params.search != null ? String(params.search) : undefined;
    const slug = params.slug != null ? String(params.slug) : undefined;
    const parent = params.parent != null ? String(params.parent) : undefined;
    const include = Array.isArray(params.include) ? params.include : undefined;

    const service = this.services.applyPageQueryFilters as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        author: author ? (this.ids.get(author) ?? author) : undefined,
        authorExclude: authorExclude ? (this.ids.get(authorExclude) ?? authorExclude) : undefined,
        after,
        search,
        slug,
        parent: parent ? (this.ids.get(parent) ?? parent) : undefined,
        include: include?.map((r) => this.ids.get(r) ?? r),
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
