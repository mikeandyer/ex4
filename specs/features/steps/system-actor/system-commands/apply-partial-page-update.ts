import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePageParams } from '../helpers/parse-params';

When(
  /^系統對頁面 "([^"]+)" 執行部分更新，(.*)$/,
  async function (this: CustomWorld, pageIdRef: string, paramsStr: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const params = parsePageParams(paramsStr);

    const service = this.services.applyPartialPageUpdate as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({
        pageId,
        title: params.title != null ? String(params.title) : undefined,
        content: params.content != null ? String(params.content) : undefined,
        parent: params.parent != null ? (this.ids.get(String(params.parent)) ?? String(params.parent)) : undefined,
        menuOrder: typeof params.menu_order === 'number' ? params.menu_order : undefined,
        password: params.password != null ? String(params.password) : undefined,
      });
      this.lastResult = {};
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
