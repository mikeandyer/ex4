/**
 * Page-Setup Handler: Mock 頁面 API 回應
 *
 * 對應 Gherkin:
 *   Given API 回傳以下頁面：
 *   Given API 回傳頁面 "PAGE-999" 不存在
 *
 * 使用 page.route() 攔截 API 請求，回傳 mock 資料。
 */
import { Given } from '@cucumber/cucumber';
import type { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('API 回傳以下頁面：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();
  const page = this.page!;

  for (const row of rows) {
    const pageId = row.id;
    const mockResponse = {
      id: pageId,
      title: { raw: row.title, rendered: row.title },
      status: row.status?.toLowerCase() ?? 'draft',
      content: { raw: row.content_raw ?? '', rendered: row.content_raw ?? '' },
      type: 'page',
      slug: row.title?.toLowerCase().replace(/\s+/g, '-') ?? '',
    };

    // Mock GET /api/pages/{id} — 覆蓋 catch-all route
    await page.route(`**/api/pages/${pageId}`, (route, request) => {
      if (request.method() === 'GET') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(mockResponse),
        });
      }
      return route.fallback();
    });

    this.ids.set(pageId, pageId);
  }
});

Given('API 回傳頁面 {string} 不存在', async function (this: CustomWorld, pageId: string) {
  const page = this.page!;

  await page.route(`**/api/pages/${pageId}`, (route, request) => {
    if (request.method() === 'GET') {
      return route.fulfill({
        status: 404,
        contentType: 'application/json',
        body: JSON.stringify({ code: 'not_found', message: '頁面不存在' }),
      });
    }
    return route.fallback();
  });
});
