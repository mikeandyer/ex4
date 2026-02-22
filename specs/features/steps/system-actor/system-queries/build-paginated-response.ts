import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統對文章集合執行分頁，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    const page = typeof params.page === 'number' ? params.page : 1;
    const perPage = typeof params.per_page === 'number' ? params.per_page : 10;
    const orderby = params.orderby != null ? String(params.orderby) : 'date';
    const order = params.order != null ? String(params.order) : 'desc';
    const context = params.context != null ? String(params.context) : 'view';
    const search = params.search != null ? String(params.search) : undefined;

    const postIds = Array.from(this.ids.entries())
      .filter(([k]) => k.startsWith('POST-'))
      .map(([, v]) => v);

    const service = this.services.buildPaginatedResponse as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        postIds,
        page,
        perPage,
        orderby,
        order,
        context,
        search,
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
