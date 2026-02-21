# 日誌實踐規範 — React TypeScript Code Patterns

> 對應核心規範：`../../日誌實踐規範.core.md`

---

## 日誌框架

前端應用的日誌主要用於開發除錯和錯誤追蹤。使用統一的 logger 工具，禁止散落的 `console.log`。

```typescript
// ❌ 直接 console.log
function handleSubmit() {
  console.log('submitting form', data);
}

// ✅ 使用統一 logger
import { logger } from '@/lib/logger';

function handleSubmit() {
  logger.debug('Submitting form', { formData: data });
}
```

### Logger 設定

```typescript
// src/lib/logger.ts
type LogLevel = 'debug' | 'info' | 'warn' | 'error';

const LOG_LEVEL: LogLevel = (process.env.NODE_ENV === 'development') ? 'debug' : 'warn';

const LEVELS: Record<LogLevel, number> = { debug: 0, info: 1, warn: 2, error: 3 };

function shouldLog(level: LogLevel): boolean {
  return LEVELS[level] >= LEVELS[LOG_LEVEL];
}

export const logger = {
  debug(message: string, data?: Record<string, unknown>) {
    if (shouldLog('debug')) console.debug(`[DEBUG] ${message}`, data ?? '');
  },
  info(message: string, data?: Record<string, unknown>) {
    if (shouldLog('info')) console.info(`[INFO] ${message}`, data ?? '');
  },
  warn(message: string, data?: Record<string, unknown>) {
    if (shouldLog('warn')) console.warn(`[WARN] ${message}`, data ?? '');
  },
  error(message: string, error?: unknown, data?: Record<string, unknown>) {
    if (shouldLog('error')) console.error(`[ERROR] ${message}`, error, data ?? '');
  },
};
```

---

## 各層日誌策略

### API Client 層

```typescript
// src/lib/api-client.ts
import { logger } from './logger';

export async function apiFetch<T>(path: string, options?: RequestInit): Promise<T> {
  logger.debug('API request', { path, method: options?.method ?? 'GET' });

  const res = await fetch(`/v1${path}`, options);

  if (!res.ok) {
    logger.warn('API error response', { path, status: res.status });
    throw new ApiError(res.status, await res.text());
  }

  logger.debug('API response', { path, status: res.status });
  return res.json();
}
```

### Hook 層

```typescript
// src/hooks/useApi.ts
import { logger } from '@/lib/logger';

export function useApi<T>(path: string) {
  useEffect(() => {
    logger.debug('Fetching data', { path });

    fetch(`/v1${path}`)
      .then(res => res.json())
      .then(data => {
        logger.debug('Data fetched', { path, count: Array.isArray(data) ? data.length : 1 });
        setData(data);
      })
      .catch(err => {
        logger.error('Fetch failed', err, { path });
      })
      .finally(() => setLoading(false));
  }, [path]);
}
```

### 錯誤邊界

```tsx
// src/components/ErrorBoundary.tsx
import { logger } from '@/lib/logger';

class ErrorBoundary extends React.Component<Props, State> {
  static getDerivedStateFromError(error: Error) {
    return { hasError: true };
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    logger.error('React error boundary caught error', error, {
      componentStack: info.componentStack ?? 'unknown',
    });
  }

  render() {
    if (this.state.hasError) {
      return <div>發生錯誤，請重新載入頁面</div>;
    }
    return this.props.children;
  }
}
```

---

## 禁止事項（前端特有）

- 不要在生產環境留下 `console.log`（使用 logger 的 level 控制）
- 不要記錄用戶 token 或敏感資料到 console
- 不要在 render 函式中使用 logger（會在每次 re-render 時觸發）

---

**適用框架**：TypeScript + React (Vite / Next.js)
