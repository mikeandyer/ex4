# 04 Refactoring — Cucumber-js + Playwright + Next.js Patterns

## Tech Stack

- TypeScript + Cucumber-js + Playwright + Next.js (App Router)

## 測試執行指令

```bash
# 重構前後都要執行
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## Next.js 組件重構目標

### 過大的組件 → 拆分子組件

```tsx
// ❌ 重構前：一個組件做太多事
export default function WebsiteListPage() {
  // ... 大量邏輯
  return (
    <div>
      {/* 大量 JSX */}
    </div>
  );
}

// ✅ 重構後：拆分為子組件
export default function WebsiteListPage() {
  return (
    <div>
      <WebsiteListHeader />
      <WebsiteTable websites={websites} />
      <WebsitePagination />
    </div>
  );
}
```

### 重複邏輯 → 自定義 Hooks

```tsx
// ❌ 重構前：每個頁面重複 fetch 邏輯
'use client';
export default function WebsiteListPage() {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    fetch('/v1/websites').then(res => res.json()).then(setData).finally(() => setLoading(false));
  }, []);
  // ...
}

// ✅ 重構後：提取為 custom hook
function useApi<T>(url: string) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    fetch(url).then(res => res.json()).then(setData).finally(() => setLoading(false));
  }, [url]);
  return { data, loading };
}

export default function WebsiteListPage() {
  const { data: websites, loading } = useApi<Website[]>('/v1/websites');
  // ...
}
```

### 重複的表單邏輯 → 表單 Hook

```tsx
// ✅ 提取為表單 hook
function useForm<T>(initialValues: T) {
  const [values, setValues] = useState(initialValues);
  const handleChange = (field: keyof T) => (e: React.ChangeEvent<HTMLInputElement>) => {
    setValues(prev => ({ ...prev, [field]: e.target.value }));
  };
  return { values, handleChange };
}
```

## Page Object 重構目標

### 重複的 locator → 共用 Page Object 方法

```typescript
// ❌ 重構前：Step Definition 中重複 locator
Then('頁面應顯示 "{string}"', async function (this: CustomWorld, text: string) {
  await expect(this.page.getByRole('cell', { name: text })).toBeVisible();
});

// ✅ 重構後：委派給 Page Object
// page-objects/website-list.page.ts
import { Page } from 'playwright';

export class WebsiteListPage {
  constructor(private page: Page) {}

  cellWithText(text: string) {
    return this.page.getByRole('cell', { name: text });
  }
}
```

### 過長的 Step Definition → 委派給 Page Object

```typescript
// ❌ 重構前：Step Definition 太長
When('用戶填入以下資料：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();
  for (const row of rows) {
    for (const [key, value] of Object.entries(row)) {
      await this.page.getByLabel(key).fill(value as string);
    }
  }
});

// ✅ 重構後：委派給 Page Object
When('用戶填入以下資料：', async function (this: CustomWorld, dataTable: DataTable) {
  const formPage = new FormPage(this.page);
  await formPage.fillForm(dataTable.hashes());
});
```

## API Client 重構

```typescript
// ❌ 重構前：散落的 fetch 呼叫
fetch('/v1/websites', { method: 'POST', headers: { ... }, body: ... });
fetch('/v1/domains', { method: 'GET', headers: { ... } });

// ✅ 重構後：API client module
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

**適用框架**：TypeScript + Cucumber-js + Playwright + Next.js (App Router)
