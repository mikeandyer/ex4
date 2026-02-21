# SOLID 設計原則 — React TypeScript Code Patterns

> 對應核心規範：`../../SOLID設計原則.core.md`

---

## S - Single Responsibility Principle（單一職責原則）

```tsx
// ❌ 組件做太多事
function OrderPage() {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch('/v1/orders')
      .then(res => res.json())
      .then(data => setOrders(data))
      .finally(() => setLoading(false));
  }, []);

  const handleDelete = async (id: string) => {
    await fetch(`/v1/orders/${id}`, { method: 'DELETE' });
    setOrders(prev => prev.filter(o => o.id !== id));
  };

  if (loading) return <Spinner />;
  return (
    <div>
      <h1>訂單列表</h1>
      {orders.map(order => (
        <div key={order.id}>
          <span>{order.name}</span>
          <button onClick={() => handleDelete(order.id)}>刪除</button>
        </div>
      ))}
    </div>
  );
}

// ✅ 職責分離
// hooks/useOrders.ts — 資料獲取邏輯
function useOrders() {
  const [orders, setOrders] = useState<Order[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch('/v1/orders')
      .then(res => res.json())
      .then(setOrders)
      .finally(() => setLoading(false));
  }, []);

  const remove = async (id: string) => {
    await fetch(`/v1/orders/${id}`, { method: 'DELETE' });
    setOrders(prev => prev.filter(o => o.id !== id));
  };

  return { orders, loading, remove };
}

// components/OrderList.tsx — 純展示
function OrderList({ orders, onDelete }: { orders: Order[]; onDelete: (id: string) => void }) {
  return (
    <ul>
      {orders.map(order => (
        <OrderCard key={order.id} order={order} onDelete={onDelete} />
      ))}
    </ul>
  );
}

// pages/OrderPage.tsx — 組合
function OrderPage() {
  const { orders, loading, remove } = useOrders();
  if (loading) return <Spinner />;
  return <OrderList orders={orders} onDelete={remove} />;
}
```

---

## D - Dependency Inversion Principle（依賴反轉原則）

```typescript
// ✅ API Client 作為抽象，可在測試中替換
// lib/api-client.ts
export interface ApiClient {
  get<T>(path: string): Promise<T>;
  post<T>(path: string, body: unknown): Promise<T>;
}

export const apiClient: ApiClient = {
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
