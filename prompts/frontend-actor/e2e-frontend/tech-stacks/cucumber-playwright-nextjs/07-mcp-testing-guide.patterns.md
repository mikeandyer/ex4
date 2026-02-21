# 07 MCP Testing Guide — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Next.js (App Router) + MCP Chrome DevTools + MSW

## MCP 工具對應 Playwright 操作

| MCP 工具 | 對應 Playwright 操作 | 用途 |
|----------|-------------------|------|
| `take_snapshot` | — | 取得頁面 a11y 樹狀結構（元素 uid） |
| `take_screenshot` | `page.screenshot()` | 截圖（視覺確認） |
| `click` | `page.click()` | 點擊元素 |
| `fill` | `page.fill()` | 填入文字 |
| `fill_form` | 多次 `page.fill()` | 填入表單 |
| `press_key` | `page.keyboard.press()` | 按鍵操作 |
| `navigate_page` | `page.goto()` | 導航到 URL |
| `wait_for` | `page.waitForSelector()` | 等待文字出現 |
| `hover` | `page.hover()` | hover 元素 |
| `evaluate_script` | `page.evaluate()` | 執行 JavaScript |

## Mode 3: MSW（Mock Service Worker）Setup

### 安裝 MSW

```bash
npm install --save-dev msw
npx msw init public/ --save
```

### 建立 Mock Handler

```typescript
// src/mocks/handlers.ts
import { http, HttpResponse } from 'msw';

export const handlers = [
  http.get('/v1/websites', () => {
    return HttpResponse.json([
      { name: 'My Website', status: 'ACTIVE' },
    ]);
  }),

  http.post('/v1/websites', async ({ request }) => {
    const body = await request.json();
    return HttpResponse.json({ id: 'new-id', ...body }, { status: 201 });
  }),

  // 從 Playwright mock 資料（靜態 JSON）或 api.yml 產生更多 handlers
];
```

### 瀏覽器端 Service Worker

```typescript
// src/mocks/browser.ts
import { setupWorker } from 'msw/browser';
import { handlers } from './handlers';

export const worker = setupWorker(...handlers);
```

### 條件式啟動（Next.js App Router）

```typescript
// src/app/providers.tsx
'use client';

import { useEffect, useState } from 'react';

export function MSWProvider({ children }: { children: React.ReactNode }) {
  const [ready, setReady] = useState(false);

  useEffect(() => {
    if (process.env.NEXT_PUBLIC_ENABLE_MSW !== 'true') {
      setReady(true);
      return;
    }
    import('../mocks/browser').then(({ worker }) => {
      worker.start().then(() => setReady(true));
    });
  }, []);

  if (!ready) return null;
  return <>{children}</>;
}
```

```tsx
// src/app/layout.tsx
import { MSWProvider } from './providers';

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html>
      <body>
        <MSWProvider>{children}</MSWProvider>
      </body>
    </html>
  );
}
```

## Mode 3 啟動指令

```bash
# 啟動 Next.js + MSW
NEXT_PUBLIC_ENABLE_MSW=true npm run dev
# 等待 "Local: http://localhost:3000" 訊息
# MSW 會在 Chrome Console 顯示 "[MSW] Mocking enabled."
```

## Mode 4 啟動指令

```bash
# Next.js Full-Stack：前端 + API Routes 共用同一個 dev server
# Step 1: 啟動 Next.js dev server
npm run dev
# 等待 "Local: http://localhost:3000" 訊息

# Step 2: 在 Chrome 中開啟 http://localhost:3000
# Step 3: 使用 MCP 工具開始測試
```

## MCP 互動操作範例

### 認證處理

```
# 方式 A: 透過 evaluate_script 設定 localStorage
[evaluate_script]
  function: () => localStorage.setItem('token', 'test-jwt-token')

# 方式 B: 透過 UI 操作登入
[navigate_page] url: http://localhost:3000/login
[take_snapshot] → 找到 username, password 輸入框
[fill] uid=username-input, value="alice@test.com"
[fill] uid=password-input, value="password123"
[click] uid=login-button
[wait_for] text="歡迎"
```

### 典型頁面測試

```
# 導航到網站列表頁面
[navigate_page] url: http://localhost:3000/websites

# 確認頁面結構
[take_snapshot]
→ 確認是否看到 "網站列表" heading
→ 確認是否看到網站資料

# 截圖視覺確認
[take_screenshot]

# 操作：點擊建立按鈕
[click] uid=create-button

# 等待表單出現
[wait_for] text="建立新網站"

# 填入表單
[fill] uid=website-name-input, value="我的新網站"
[click] uid=submit-button

# 等待結果
[wait_for] text="建立成功"
```

### 測試資料管理（Mode 4）

```
# 透過 evaluate_script 呼叫 API 建立測試資料
[evaluate_script]
  function: async () => {
    const response = await fetch('/v1/websites', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: 'Test Website' }),
    });
    return response.json();
  }
```

## Mock 資料共用結構

```
${SPECS_ROOT_DIR}/
  features/
    helpers/
      mock-data/                        ← 共用的靜態 Mock 資料
        websites.json
        domains.json
        billing.json
      mock-test-data-strategy.ts        ← Playwright Mode 1 使用
      real-test-data-strategy.ts        ← Mode 2 使用

${SRC_DIR}/
  mocks/
    handlers.ts                         ← MSW handlers，讀取同一組資料
    browser.ts                          ← MSW Service Worker setup
```

## Strategy 切換

```bash
# Mode 3 (Mock):
$ NEXT_PUBLIC_ENABLE_MSW=true npm run dev
→ Chrome 開啟 localhost:3000
→ MSW 自動攔截 API

# Mode 4 (Real):
$ npm run dev
→ Chrome 開啟 localhost:3000
→ API 打到 Next.js API Routes（真實後端）
```

---

**適用框架**：TypeScript + Next.js (App Router) + MCP Chrome DevTools + MSW
**設計模式**：Environment Strategy（Mock ↔ Real 環境切換）
