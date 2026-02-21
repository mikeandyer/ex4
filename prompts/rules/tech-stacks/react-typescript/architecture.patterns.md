# 程式架構規範 — React TypeScript Code Patterns

> 對應核心規範：`../../程式架構規範.core.md`

---

## 檔案組織結構

### 前端程式碼目錄結構（範例）

```
src/
├── app/                       # 頁面（App Router 或 React Router）
│   ├── layout.tsx
│   ├── page.tsx
│   ├── websites/
│   │   ├── page.tsx           # 網站列表頁面
│   │   └── new/
│   │       └── page.tsx       # 建立網站頁面
│   └── billing/
│       └── page.tsx           # 帳務頁面
├── components/                # 共用 UI 組件
│   ├── WebsiteCard.tsx
│   ├── WebsiteForm.tsx
│   └── Toast.tsx
├── hooks/                     # 自定義 Hooks
│   ├── useApi.ts
│   ├── useAuth.ts
│   └── useForm.ts
├── lib/                       # 核心工具
│   ├── api-client.ts         # API Client
│   └── auth.ts               # 認證相關
└── types/                     # TypeScript 型別定義
    ├── website.ts
    └── domain.ts
```

---

## 分層架構（前端版）

### Layer 1: Page（頁面組件）

**職責**：組合子組件，協調資料流

```tsx
// src/app/websites/page.tsx
'use client';

import { useApi } from '@/hooks/useApi';
import { WebsiteList } from '@/components/WebsiteList';
import type { Website } from '@/types/website';

export default function WebsiteListPage() {
  const { data: websites, loading } = useApi<Website[]>('/websites');

  if (loading) return <div>Loading...</div>;
  return <WebsiteList websites={websites ?? []} />;
}
```

### Layer 2: Component（UI 組件）

**職責**：接收 props 渲染 UI，處理用戶互動

```tsx
// src/components/WebsiteList.tsx
import { WebsiteCard } from './WebsiteCard';
import type { Website } from '@/types/website';

interface Props {
  websites: Website[];
}

export function WebsiteList({ websites }: Props) {
  return (
    <div>
      <h1>網站列表</h1>
      <ul>
        {websites.map(site => (
          <WebsiteCard key={site.id} website={site} />
        ))}
      </ul>
    </div>
  );
}
```

### Layer 3: Hook（資料與狀態邏輯）

**職責**：封裝資料獲取、狀態管理、副作用

```typescript
// src/hooks/useApi.ts
import { useState, useEffect } from 'react';

export function useApi<T>(path: string) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch(`/v1${path}`)
      .then(res => res.json())
      .then(setData)
      .finally(() => setLoading(false));
  }, [path]);

  return { data, loading };
}
```

### Layer 4: API Client（資料存取）

**職責**：封裝 HTTP 請求，處理認證 header

```typescript
// src/lib/api-client.ts
export const apiClient = {
  async get<T>(path: string): Promise<T> {
    const res = await fetch(`/v1${path}`, { headers: getAuthHeaders() });
    return res.json();
  },
  async post<T>(path: string, body: unknown): Promise<T> {
    const res = await fetch(`/v1${path}`, {
      method: 'POST',
      headers: { ...getAuthHeaders(), 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    return res.json();
  },
};
```

---

## 常見錯誤

### 業務邏輯寫在 Component

```tsx
// ❌ 錯誤：組件直接處理 fetch + 業務邏輯
function WebsiteListPage() {
  const [websites, setWebsites] = useState([]);
  useEffect(() => {
    fetch('/v1/websites').then(res => res.json()).then(setWebsites);
  }, []);
  // ...直接操作 DOM
}
```

```tsx
// ✅ 正確：委派給 hook
function WebsiteListPage() {
  const { data: websites, loading } = useApi<Website[]>('/websites');
  return <WebsiteList websites={websites ?? []} />;
}
```

### 硬編碼 API URL

```typescript
// ❌ 錯誤
fetch('http://localhost:8000/v1/websites');

// ✅ 正確：使用相對路徑（由 proxy/rewrites 處理）
fetch('/v1/websites');
```

---

**適用框架**：TypeScript + React (App Router / Vite)
