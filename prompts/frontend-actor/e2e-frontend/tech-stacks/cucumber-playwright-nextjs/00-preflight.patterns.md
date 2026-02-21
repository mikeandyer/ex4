# 00 Pre-Flight Check — Cucumber-js + Playwright + Next.js Patterns

## World 物件與 Hooks 結構檢查

### support/world.ts 結構檢查

```typescript
// ${ALL_FEATURES_DIR}/support/world.ts 必須包含：

import { World, setWorldConstructor } from '@cucumber/cucumber';
import { Browser, BrowserContext, Page } from 'playwright';

export class CustomWorld extends World {
  browser!: Browser;
  context!: BrowserContext;
  page!: Page;
  baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';

  // 前端測試狀態
  targetPath: string | null = null;
  currentUser: string | null = null;
  authToken: string | null = null;
  lastCreatedId: string | null = null;
  strategy!: TestDataStrategy;

  async ensureNavigated(): Promise<void> {
    if (this.targetPath) {
      await this.page.goto(`${this.baseUrl}${this.targetPath}`);
      await this.page.waitForLoadState('networkidle');
      this.targetPath = null;
    }
  }
}

setWorldConstructor(CustomWorld);
```

### support/hooks.ts 結構檢查

```typescript
// ${ALL_FEATURES_DIR}/support/hooks.ts 必須包含：

import { BeforeAll, Before, After, AfterAll } from '@cucumber/cucumber';
import { chromium, Browser } from 'playwright';
import { CustomWorld } from './world';

let browser: Browser;

BeforeAll(async function () {
  browser = await chromium.launch();
});

Before(async function (this: CustomWorld) {
  this.browser = browser;
  this.context = await browser.newContext();
  this.page = await this.context.newPage();
});

After(async function (this: CustomWorld) {
  await this.context.close();
});

AfterAll(async function () {
  await browser.close();
});
```

### 檢查項目

| 檔案 | 檢查內容 | 狀態 |
|------|---------|------|
| `${ALL_FEATURES_DIR}/support/world.ts` | 檔案存在 | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/world.ts` | 匯出 `CustomWorld` class | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/world.ts` | 包含 `page: Page` 屬性 | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/world.ts` | 包含 `ensureNavigated()` 方法 | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/hooks.ts` | 檔案存在 | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/hooks.ts` | BeforeAll 啟動瀏覽器 | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/hooks.ts` | Before 建立新 context + page | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/hooks.ts` | After 關閉 context | ✅/❌ |
| `${ALL_FEATURES_DIR}/support/hooks.ts` | AfterAll 關閉瀏覽器 | ✅/❌ |

## sitemap.yml 結構檢查

sitemap.yml 作為前端路由 SSOT，必須包含以下結構：

```yaml
# ${SITEMAP_SPECS_PATH}
pages:
  - name: "網站列表"
    path: /websites
    auth: required
    api_calls:
      - GET /v1/websites
    components:
      - WebsiteList
      - WebsiteCard
```

### 驗證規則

- Feature 中的 `「{page}」頁面` 必須對應 sitemap.yml 中某個 entry 的 `name`
- sitemap.yml 的 `api_calls` 中每個 endpoint 必須存在於 `${API_SPECS_PATH}`
- Feature Background 有 `用戶已登入` → 對應頁面的 `auth` 應為 `required`

## cucumber.js 設定檔檢查

```javascript
// cucumber.js 必須包含：
module.exports = {
  default: {
    require: [
      '${STEP_DEFINITIONS_DIR}/**/*.ts',
      '${ALL_FEATURES_DIR}/support/**/*.ts',
    ],
    requireModule: ['ts-node/register'],
    format: ['progress-bar'],
  },
};
```

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
