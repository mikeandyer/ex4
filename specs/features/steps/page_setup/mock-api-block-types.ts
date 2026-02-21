/**
 * Page-Setup Handler: Mock 區塊類型 API 回應
 *
 * 對應 Gherkin:
 *   Given API 回傳以下區塊類型：
 *
 * 使用 page.route() 攔截 GET /api/block-types 請求。
 */
import { Given } from '@cucumber/cucumber';
import type { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('API 回傳以下區塊類型：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();
  const page = this.page!;

  const mockBlockTypes = rows.map((row) => ({
    name: row.name,
    title: row.title,
    category: row.category,
    is_dynamic: row.is_dynamic === 'true',
    api_version: Number(row.api_version ?? 3),
    description: '',
    icon: '',
    attributes: {},
    supports: {},
    keywords: [],
  }));

  // Mock GET /api/block-types — 覆蓋 catch-all route
  await page.route('**/api/block-types', (route, request) => {
    if (request.method() === 'GET') {
      return route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(mockBlockTypes),
      });
    }
    return route.fallback();
  });

  // 存到 memo 供後續步驟驗證
  this.memo.set('mockBlockTypes', mockBlockTypes);
});
