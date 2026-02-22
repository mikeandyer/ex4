import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統驗證建立文章輸入，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    let title: string | undefined;
    if (paramsStr.includes('title 未提供')) {
      title = undefined;
    } else if (paramsStr.includes('201 個字的字串')) {
      title = 'x'.repeat(201);
    } else {
      title = params.title != null ? String(params.title) : undefined;
    }
    const format = params.format != null ? String(params.format) : undefined;
    const categories = Array.isArray(params.categories) ? params.categories.map((r) => this.ids.get(r) ?? r) : undefined;
    const tags = Array.isArray(params.tags) ? params.tags.map((r) => this.ids.get(r) ?? r) : undefined;
    const status = params.status != null ? String(params.status) : undefined;
    const date = paramsStr.includes('date 未提供') ? undefined : (params.date != null ? String(params.date) : undefined);
    const password = params.password != null ? String(params.password) : undefined;
    const sticky = params.sticky === true;

    const service = this.services.validateCreateInput as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        title,
        format,
        categoryIds: categories,
        tagIds: tags,
        status,
        date,
        password,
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
