# 07 MCP Testing Guide — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + React (Vite) + MCP Chrome DevTools + MSW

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
cd frontend && npm install --save-dev msw
npx msw init public/ --save
```

### 建立 Mock Handler

```typescript
// frontend/src/mocks/handlers.ts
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
// frontend/src/mocks/browser.ts
import { setupWorker } from 'msw/browser';
import { handlers } from './handlers';

export const worker = setupWorker(...handlers);
```

### 條件式啟動

```typescript
// frontend/src/main.tsx
async function enableMocking() {
  if (import.meta.env.VITE_ENABLE_MSW !== 'true') {
    return;
  }
  const { worker } = await import('./mocks/browser');
  return worker.start();
}

enableMocking().then(() => {
  // render React app
});
```

### Vite 環境變數設定

```typescript
// frontend/vite.config.ts
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      '/v1': {
        target: 'http://localhost:8000',
        changeOrigin: true,
      },
    },
  },
});
```

## Mode 3 啟動指令

```bash
# 啟動 Vite + MSW
cd frontend && VITE_ENABLE_MSW=true npm run dev
# 等待 "Local: http://localhost:5173" 訊息
# MSW 會在 Chrome Console 顯示 "[MSW] Mocking enabled."
```

## Mode 4 啟動指令

```bash
# Step 1: 啟動後端（另一個 terminal）
SERVER_MODE=uvicorn USE_REAL_ADAPTERS=1 behave specs/features/ --no-capture
# 等待 "Uvicorn running on http://localhost:8000" 訊息

# Step 2: 啟動前端（另一個 terminal）
cd frontend && npm run dev
# 等待 "Local: http://localhost:5173" 訊息

# Step 3: 在 Chrome 中開啟 http://localhost:5173
# Step 4: 使用 MCP 工具開始測試
# Step 5: 測試完畢 → 在 Step 1 的 terminal 按 Ctrl+C → environment.py after_all() 自動清理
```

## MCP 互動操作範例

### 認證處理

```
# 方式 A: 透過 evaluate_script 設定 localStorage
[evaluate_script]
  function: () => localStorage.setItem('token', 'test-jwt-token')

# 方式 B: 透過 UI 操作登入
[navigate_page] url: http://localhost:5173/login
[take_snapshot] → 找到 username, password 輸入框
[fill] uid=username-input, value="alice@test.com"
[fill] uid=password-input, value="password123"
[click] uid=login-button
[wait_for] text="歡迎"
```

### 典型頁面測試

```
# 導航到網站列表頁面
[navigate_page] url: http://localhost:5173/websites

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
specs-frontend/
  fixtures/
    mock-data/              ← 共用的靜態 Mock 資料
      websites.json
      domains.json
      billing.json
    strategies/
      mock-test-data-strategy.ts  ← Playwright Mode 1 使用
frontend/
  src/
    mocks/
      handlers.ts           ← MSW handlers，讀取同一組資料
      browser.ts            ← MSW Service Worker setup
```

## Strategy 切換

```bash
# Mode 3 (Mock):
$ cd frontend && VITE_ENABLE_MSW=true npm run dev
→ Chrome 開啟 localhost:5173
→ MSW 自動攔截 API

# Mode 4 (Real):
$ SERVER_MODE=uvicorn USE_REAL_ADAPTERS=1 behave specs/features/ --no-capture  ← terminal 1
$ cd frontend && npm run dev                                                    ← terminal 2
→ Chrome 開啟 localhost:5173
→ API 打到真實後端
→ 測試完畢 Ctrl+C terminal 1 → environment.py 自動清理
```

---

**適用框架**：TypeScript + React (Vite) + MCP Chrome DevTools + MSW
**文件建立日期**：2026-02-18
**文件版本**：Frontend-Actor E2E Playwright-BDD Version 1.0
**設計模式**：Environment Strategy（Mock ↔ Real 環境切換）
