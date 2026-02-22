import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePageParams } from '../helpers/parse-params';

When(
  /^系統更新頁面 "([^"]+)" 的關聯資料，(?!meta:)(.*)$/,
  async function (this: CustomWorld, pageIdRef: string, paramsStr: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const params = parsePageParams(paramsStr);

    const featuredMedia =
      params.featured_media != null ? (this.ids.get(String(params.featured_media)) ?? String(params.featured_media)) : undefined;

    const service = this.services.updatePageAssociations as { execute(cmd: unknown): Promise<unknown> };

    try {
      await service.execute({
        pageId,
        featuredMedia,
      });
      this.lastResult = {};
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
