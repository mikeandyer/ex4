# Page-Setup Handler — Cucumber-js + Playwright + Next.js Patterns

## Auth 設定（Strategy 委派）

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('用戶 {string} 已登入', async function (this: CustomWorld, userName: string) {
  // 1. Real 模式：確保用戶存在於 DB（Mock 模式：no-op）
  await this.strategy.ensureUserExists(userName);

  // 2. 取得 token（Mock: fake token / Real: 真實 JWT）
  const token = this.strategy.getAuthToken(userName);

  // 3. 注入 auth state + fetch interceptor（頁面載入前）
  await this.page.addInitScript((t) => {
    localStorage.setItem('auth_token', t);

    // Wrap fetch to auto-inject Authorization header
    const _fetch = window.fetch;
    window.fetch = function (input, init = {}) {
      const headers = new Headers((init as RequestInit).headers);
      if (!headers.has('Authorization')) {
        headers.set('Authorization', `Bearer ${t}`);
      }
      return _fetch.call(this, input, { ...init, headers } as RequestInit);
    };
  }, token);

  // 4. 儲存用戶資訊到 World（供後續步驟使用）
  this.currentUser = userName;
  this.authToken = token;
});
```

---

## 頁面導航（Deferred）

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given(/^用戶在「(.+)」頁面$/, async function (this: CustomWorld, pageName: string) {
  // 1. 從 sitemap.yml 查找路由
  const routes: Record<string, string> = {
    '網站列表': '/websites',
    '建立網站': '/websites/new',
    '網站詳情': '/websites/:id',
    '方案定價': '/billing/pricing',
    '帳務總覽': '/billing',
    '網域列表': '/domains',
    '註冊網域': '/domains/new',
    '網域詳情': '/domains/:id',
  };

  const path = routes[pageName];
  if (!path) throw new Error(`未知的頁面名稱: ${pageName}`);

  // 2. Deferred navigation：只設定目標，不立即導航
  //    實際導航在 When/Then 步驟呼叫 this.ensureNavigated() 時觸發
  this.targetPath = path;
});
```

---

## API 資料設定（Strategy 委派 — 成功回應）

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given(/^API 回傳以下(.+)：$/, async function (this: CustomWorld, resource: string, dataTable: DataTable) {
  const rows = dataTable.hashes();
  // 委派給 Strategy：
  //   Mock → this.page.route() 攔截，回傳 rows 作為假資料
  //   Real → 呼叫真實 API / Seed API 建立 rows 對應的資料
  await this.strategy.setupApiResponse(this.page, resource.trim(), rows);
});
```

---

## API 錯誤設定（Strategy 委派 — 錯誤回應）

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given('API 回傳錯誤 {int}', async function (this: CustomWorld, statusCode: number) {
  // 委派給 Strategy：
  //   Mock → this.page.route() 回傳指定 status code
  //   Real → 此步驟對應的場景應標記 @mock-only，由 --tags 過濾自動跳過
  await this.strategy.setupApiError(this.page, 'default', statusCode);
});
```

---

## API 錯誤設定（指定 Endpoint）

```typescript
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';

Given(/^API 「(.+)」回傳錯誤 (\d+)，訊息為 "(.+)"$/, async function (this: CustomWorld, endpoint: string, statusCode: string, message: string) {
  await this.strategy.setupApiErrorForEndpoint(this.page, endpoint, parseInt(statusCode, 10), message);
});
```

---

## Strategy 委派 vs 直接 Mock

```typescript
// ✅ 正確：委派給 strategy
await this.strategy.setupApiResponse(this.page, resource, rows);

// ❌ 錯誤：直接 mock
await this.page.route('**/v1/websites', (route) => { ... });
```

---

## Auth 委派 vs 硬編碼

```typescript
// ✅ 正確：委派給 strategy
await this.strategy.ensureUserExists(userName);
const token = this.strategy.getAuthToken(userName);

// ❌ 錯誤：硬編碼
const token = `mock-jwt-token-for-${userName}`;
```

---

## Deferred vs 立即導航

```typescript
// ✅ 正確：deferred
this.targetPath = path;

// ❌ 錯誤：立即導航
await this.page.goto(`${this.baseUrl}${path}`);
await this.page.waitForLoadState('networkidle');
```

---

## Import

```typescript
import { Given } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '../../support/world';
```
