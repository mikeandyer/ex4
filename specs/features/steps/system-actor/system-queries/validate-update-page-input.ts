import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePageParams } from '../helpers/parse-params';

async function runValidateUpdatePageInput(
  this: CustomWorld,
  pageId: string,
  params: Record<string, unknown>,
) {
  const service = this.services.validateUpdatePageInput as { execute(cmd: unknown): Promise<unknown> };
  try {
    const result = await service.execute({
      pageId,
      title: params.title != null ? String(params.title) : undefined,
      content: params.content != null ? String(params.content) : undefined,
      parent: params.parent != null ? String(params.parent) : undefined,
      template: params.template != null ? String(params.template) : undefined,
      menuOrder: typeof params.menu_order === 'number' ? params.menu_order : undefined,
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
}

When(
  /^系統驗證更新頁面 "([^"]+)" 的輸入，(.*)$/,
  async function (this: CustomWorld, pageIdRef: string, paramsStr: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const params = parsePageParams(paramsStr) as Record<string, unknown>;
    await runValidateUpdatePageInput.call(this, pageId, params);
  },
);

When(
  /^系統驗證更新頁面輸入，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePageParams(paramsStr) as Record<string, unknown>;
    const pageIdRaw = params.pageId ?? params.page_id;
    const pageId = pageIdRaw != null ? (this.ids.get(String(pageIdRaw)) ?? String(pageIdRaw)) : '';
    const parentRaw = params.parent;
    if (parentRaw != null) {
      params.parent = this.ids.get(String(parentRaw)) ?? String(parentRaw);
    }
    await runValidateUpdatePageInput.call(this, pageId, params);
  },
);
