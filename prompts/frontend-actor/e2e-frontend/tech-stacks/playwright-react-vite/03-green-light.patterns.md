# 03 Green Light — Playwright + React + Vite Patterns

## Tech Stack

- TypeScript + Playwright + playwright-bdd + React (Vite)

## 測試執行指令

### 開發階段（快速迭代）

```bash
# 執行特定 feature 的測試
npx bddgen && npx playwright test --grep "create-website"
```

### 完成階段（總回歸測試）

```bash
# 執行所有測試
npx bddgen && npx playwright test
```

## 最小增量原則範例

```tsx
// ❌ 做太多了（測試沒要求）
function CreateWebsitePage() {
  return (
    <div>
      <AnimatedHeader />           {/* 沒測試 */}
      <CreateWebsiteForm />
      <RecommendedTemplates />     {/* 沒測試 */}
      <Footer />                   {/* 沒測試 */}
    </div>
  );
}

// ✅ 剛好夠（只實作測試要求的）
function CreateWebsitePage() {
  return (
    <div>
      <CreateWebsiteForm />
    </div>
  );
}
```

## React 組件實作範例

### 列表頁面

```tsx
// src/pages/WebsiteListPage.tsx
import { useEffect, useState } from 'react';

interface Website {
  name: string;
  status: string;
}

export default function WebsiteListPage() {
  const [websites, setWebsites] = useState<Website[]>([]);

  useEffect(() => {
    fetch('/v1/websites')
      .then(res => res.json())
      .then(data => setWebsites(data));
  }, []);

  return (
    <div>
      <h1>網站列表</h1>
      <ul>
        {websites.map((site) => (
          <li key={site.name}>{site.name} - {site.status}</li>
        ))}
      </ul>
    </div>
  );
}
```

### 表單頁面

```tsx
// src/pages/CreateWebsitePage.tsx
import { useState } from 'react';

export default function CreateWebsitePage() {
  const [name, setName] = useState('');

  const handleSubmit = async () => {
    await fetch('/v1/websites', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name }),
    });
  };

  return (
    <form onSubmit={(e) => { e.preventDefault(); handleSubmit(); }}>
      <label>
        網站名稱
        <input
          type="text"
          value={name}
          onChange={(e) => setName(e.target.value)}
        />
      </label>
      <button type="submit">建立</button>
    </form>
  );
}
```

## 常見錯誤修復

### Timeout — locator not found

```
Error: locator.click: Timeout 30000ms exceeded.
Waiting for locator('[data-testid="submit-button"]')
```

**修復**：在 React 組件中添加對應的 button：
```tsx
<button type="submit" data-testid="submit-button">建立</button>
```

### getByRole not matching

```
Error: expect(getByRole('heading')).toHaveText('網站列表')
```

**修復**：確保 React 組件使用正確的 HTML 語意標籤：
```tsx
<h1>網站列表</h1>  // getByRole('heading') 會匹配 h1-h6
```

### page.route() 未攔截

```
Error: net::ERR_CONNECTION_REFUSED
```

**修復**：確認 mock URL pattern 對齊 api.yml endpoint：
```typescript
// ❌ URL 不匹配
await page.route('**/api/websites', ...);

// ✅ 與 api.yml 對齊
await page.route('**/v1/websites', ...);
```

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
