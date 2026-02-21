# Page-Setup Handler — Playwright + React + Vite Patterns

## Auth 設定（Strategy 委派）

```typescript
Given('用戶 {string} 已登入', async ({ page, world }, userName: string) => {
  // 1. Real 模式：確保用戶存在於 DB（Mock 模式：no-op）
  await world.strategy.ensureUserExists(userName);

  // 2. 取得 token（Mock: fake token / Real: 真實 HS256 JWT）
  const token = world.strategy.getAuthToken(userName);

  // 3. 注入 auth state + fetch interceptor（頁面載入前）
  await page.addInitScript((t) => {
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

  // 4. 儲存用戶資訊到 world（供後續步驟使用）
  world.currentUser = userName;
  world.authToken = token;
});
```

---

## 頁面導航（Deferred）

```typescript
Given(/^用戶在「(.+)」頁面$/, async ({ page, world }, pageName: string) => {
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
  //    實際導航在 When/Then 步驟呼叫 world.ensureNavigated() 時觸發
  world.targetPath = path;
});
```

---

## API 資料設定（Strategy 委派 — 成功回應）

```typescript
Given(/^API 回傳以下(.+)：$/, async ({ page, world }, resource: string, dataTable: DataTable) => {
  const rows = dataTable.hashes();
  // 委派給 Strategy：
  //   Mock → page.route() 攔截，回傳 rows 作為假資料
  //   Real → 呼叫真實 API / Seed API 建立 rows 對應的資料
  await world.strategy.setupApiResponse(page, resource.trim(), rows, world);
});
```

---

## API 錯誤設定（Strategy 委派 — 錯誤回應）

```typescript
Given('API 回傳錯誤 {int}', async ({ page, world }, statusCode: number) => {
  // 委派給 Strategy：
  //   Mock → page.route() 回傳指定 status code
  //   Real → 此步驟對應的場景應標記 @mock-only，由 grepInvert 自動跳過
  await world.strategy.setupApiError(page, statusCode, world);
});
```

---

## API 錯誤設定（指定 Endpoint）

```typescript
Given(/^API 「(.+)」回傳錯誤 (\d+)，訊息為 "(.+)"$/, async ({ page, world }, endpoint: string, statusCode: string, message: string) => {
  await world.strategy.setupApiErrorForEndpoint(page, endpoint, parseInt(statusCode, 10), message, world);
});
```

---

## Strategy 委派 vs 直接 Mock

```typescript
// ✅ 正確：委派給 strategy
await world.strategy.setupApiResponse(page, resource, rows, world);

// ❌ 錯誤：直接 mock
await page.route('**/v1/websites', (route) => { ... });
```

---

## Auth 委派 vs 硬編碼

```typescript
// ✅ 正確：委派給 strategy
await world.strategy.ensureUserExists(userName);
const token = world.strategy.getAuthToken(userName);

// ❌ 錯誤：硬編碼
const token = `mock-jwt-token-for-${userName}`;
```

---

## Deferred vs 立即導航

```typescript
// ✅ 正確：deferred
world.targetPath = path;

// ❌ 錯誤：立即導航
await page.goto(path);
await page.waitForLoadState('networkidle');
```

---

## Import

```typescript
import { Given } from '../../../fixtures/base.fixture';
```
