# 03 Green Light — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

## 測試執行指令

### 開發階段（快速迭代）

```bash
# 執行特定 feature 的測試
npx cucumber-js ${FEATURE_DIR}/create-website.feature
```

### 完成階段（總回歸測試）

```bash
# 執行所有測試
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## 最小增量原則範例

```tsx
// ❌ 做太多了（測試沒要求）
export default function CreateWebsitePage() {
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
export default function CreateWebsitePage() {
  return (
    <div>
      <CreateWebsiteForm />
    </div>
  );
}
```

## Next.js App Router 組件實作範例

### 列表頁面（Server Component + Client Component）

```tsx
// src/app/websites/page.tsx
import WebsiteList from '@/components/WebsiteList';

export default function WebsiteListPage() {
  return (
    <div>
      <h1>網站列表</h1>
      <WebsiteList />
    </div>
  );
}
```

```tsx
// src/components/WebsiteList.tsx
'use client';

import { useEffect, useState } from 'react';

interface Website {
  name: string;
  status: string;
}

export default function WebsiteList() {
  const [websites, setWebsites] = useState<Website[]>([]);

  useEffect(() => {
    fetch('/v1/websites')
      .then(res => res.json())
      .then(data => setWebsites(data));
  }, []);

  return (
    <ul>
      {websites.map((site) => (
        <li key={site.name}>{site.name} - {site.status}</li>
      ))}
    </ul>
  );
}
```

### 表單頁面

```tsx
// src/app/websites/new/page.tsx
'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';

export default function CreateWebsitePage() {
  const [name, setName] = useState('');
  const router = useRouter();

  const handleSubmit = async () => {
    const res = await fetch('/v1/websites', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name }),
    });
    if (res.ok) {
      router.push('/websites');
    }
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
Error: locator.fill: Timeout 30000ms exceeded.
Waiting for locator('label:has-text("網站名稱")')
```

**修復**：在 Next.js 組件中添加對應的 label + input：
```tsx
<label>
  網站名稱
  <input type="text" value={name} onChange={(e) => setName(e.target.value)} />
</label>
```

### getByRole not matching

```
Error: expect(getByRole('heading')).toHaveText('網站列表')
```

**修復**：確保組件使用正確的 HTML 語意標籤：
```tsx
<h1>網站列表</h1>  // getByRole('heading') 會匹配 h1-h6
```

### this.page.route() 未攔截

```
Error: net::ERR_CONNECTION_REFUSED
```

**修復**：確認 mock URL pattern 對齊 api.yml endpoint：
```typescript
// ❌ URL 不匹配
await this.page.route('**/api/websites', ...);

// ✅ 與 api.yml 對齊
await this.page.route('**/v1/websites', ...);
```

### Next.js hydration mismatch

```
Error: Hydration failed because the initial UI does not match what was rendered on the server.
```

**修復**：Client Component 使用 `'use client'` 指令，且不依賴 server-only 功能：
```tsx
'use client';

export default function WebsiteList() {
  // ... 使用 useState / useEffect
}
```

---

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
