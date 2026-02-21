# 程式碼品質規範 — React TypeScript Code Patterns

> 對應核心規範：`../../程式碼品質規範.core.md`

---

## Early Return 原則

```tsx
// ❌ 深層巢狀的 render
function UserProfile({ user }: { user: User | null }) {
  if (user) {
    if (user.isActive) {
      return <div>{user.name}</div>;
    } else {
      return <div>帳號已停用</div>;
    }
  } else {
    return <div>Loading...</div>;
  }
}

// ✅ Early return
function UserProfile({ user }: { user: User | null }) {
  if (!user) return <div>Loading...</div>;
  if (!user.isActive) return <div>帳號已停用</div>;

  return <div>{user.name}</div>;
}
```

---

## 靜態屬性優化

```typescript
// ❌ 每次 render 都創建
function StatusBadge({ status }: { status: string }) {
  const colorMap: Record<string, string> = {
    ACTIVE: 'green',
    INACTIVE: 'gray',
    ERROR: 'red',
  };
  return <span style={{ color: colorMap[status] }}>{status}</span>;
}

// ✅ 提升到組件外部（只創建一次）
const STATUS_COLORS: Record<string, string> = {
  ACTIVE: 'green',
  INACTIVE: 'gray',
  ERROR: 'red',
};

function StatusBadge({ status }: { status: string }) {
  return <span style={{ color: STATUS_COLORS[status] }}>{status}</span>;
}
```

---

## 命名清晰化

```tsx
// ❌ 不清楚的命名
function Comp({ data }: { data: unknown[] }) {
  return <ul>{data.map((d, i) => <li key={i}>{String(d)}</li>)}</ul>;
}

// ✅ 清晰的命名
function WebsiteList({ websites }: { websites: Website[] }) {
  return (
    <ul>
      {websites.map(website => (
        <li key={website.id}>{website.name}</li>
      ))}
    </ul>
  );
}
```

---

## DRY 原則（Don't Repeat Yourself）

```tsx
// ❌ 重複的 fetch 邏輯
function WebsiteListPage() {
  const [websites, setWebsites] = useState<Website[]>([]);
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    fetch('/v1/websites').then(r => r.json()).then(setWebsites).finally(() => setLoading(false));
  }, []);
}

function DomainListPage() {
  const [domains, setDomains] = useState<Domain[]>([]);
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    fetch('/v1/domains').then(r => r.json()).then(setDomains).finally(() => setLoading(false));
  }, []);
}

// ✅ 提取為共用 hook
function useApi<T>(path: string) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    fetch(`/v1${path}`).then(r => r.json()).then(setData).finally(() => setLoading(false));
  }, [path]);
  return { data, loading };
}

function WebsiteListPage() {
  const { data: websites, loading } = useApi<Website[]>('/websites');
}

function DomainListPage() {
  const { data: domains, loading } = useApi<Domain[]>('/domains');
}
```
