import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePageParams } from '../helpers/parse-params';

When(
  /^系統建立頁面記錄，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePageParams(paramsStr);

    const title = params.title != null ? String(params.title) : 'Untitled';
    const authorRef = params.author ?? params.requesterId;
    const authorId = authorRef
      ? (this.ids.get(String(authorRef)) ?? String(authorRef))
      : (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    const service = this.services.insertPageRecord as {
      execute(cmd: unknown): Promise<{ id: string }>;
    };

    try {
      const result = await service.execute({
        title,
        authorId,
        status: params.status != null ? String(params.status) : undefined,
        parent: params.parent != null ? (this.ids.get(String(params.parent)) ?? String(params.parent)) : undefined,
        menuOrder: typeof params.menu_order === 'number' ? params.menu_order : undefined,
        password: params.password != null ? String(params.password) : undefined,
        date: params.date != null ? String(params.date) : undefined,
        template: params.template != null ? String(params.template) : undefined,
      });
      this.lastResult = result;
      this.lastError = null;
      this.memo.set('lastPageId', result.id);
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
