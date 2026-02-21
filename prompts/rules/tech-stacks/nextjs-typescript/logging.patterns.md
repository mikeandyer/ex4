# 日誌實踐規範 — Next.js TypeScript Code Patterns

> 對應核心規範：`../../日誌實踐規範.core.md`

---

## 日誌框架

使用結構化 logger（如 `pino` 或 `winston`），在每個模組頂部宣告 logger。

```typescript
// ❌ 直接 console.log
export async function POST(request: Request) {
  console.log(`Creating order for user ${userId}`);
}

// ✅ 使用結構化 logger
import { logger } from '@/lib/logger';

export async function POST(request: Request) {
  logger.info('Creating order', { userId, itemCount: items.length });
}
```

### Logger 設定

```typescript
// src/lib/logger.ts
import pino from 'pino';

export const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: process.env.NODE_ENV === 'development'
    ? { target: 'pino-pretty', options: { colorize: true } }
    : undefined,
});

export function createChildLogger(module: string) {
  return logger.child({ module });
}
```

---

## 日誌等級範例

### ERROR

```typescript
logger.error({ err: ex, orderId }, 'Unexpected error processing order');
```

### WARNING

```typescript
logger.warn({ method, path }, 'Expired JWT token');
logger.warn({ userId, journeyId }, 'Access denied');
logger.warn({ productId, err: e.message }, 'Failed to parse plan_items');
```

### INFO

```typescript
logger.info({ orderNumber, userId, totalPrice }, 'Order created');
logger.info({ orderId, amount, method }, 'Payment submitted');
logger.info({ userId, journeyId, roleType }, 'Role granted');
```

### DEBUG

```typescript
logger.debug({ orderNumber, userId }, 'Fetching order');
logger.debug({ statusFilter, count: products.length }, 'Product list fetched');
```

---

## API 層（Route Handlers）

```typescript
// src/app/api/orders/route.ts
import { createChildLogger } from '@/lib/logger';
import { NextResponse } from 'next/server';
import { authenticate } from '@/lib/auth';

const log = createChildLogger('api.orders');

export async function POST(request: Request) {
  const userId = await authenticate(request);
  const body = await request.json();
  log.info({ userId, itemCount: body.items?.length }, 'Creating order');

  const result = await orderService.createOrder(userId, body);
  return NextResponse.json({ success: true, data: result }, { status: 201 });
}
```

---

## Service 層

```typescript
// src/services/order-service.ts
import { createChildLogger } from '@/lib/logger';

const log = createChildLogger('services.order');

export class OrderService {
  async createOrder(userId: string, input: CreateOrderInput) {
    log.debug({ userId }, 'Creating order');

    // ... 業務邏輯 ...

    const order = await this.orderRepo.save(orderData);
    log.info(
      { orderNumber: order.orderNumber, userId, totalPrice, itemCount: items.length },
      'Order created',
    );

    return order;
  }
}
```

---

## Security 層（Auth Middleware）

```typescript
// src/lib/auth.ts
import { createChildLogger } from '@/lib/logger';
import jwt from 'jsonwebtoken';

const log = createChildLogger('auth');

export async function authenticate(request: Request): Promise<string> {
  const { method } = request;
  const path = new URL(request.url).pathname;
  log.info({ method, path }, 'Incoming request');

  const token = request.headers.get('Authorization')?.replace('Bearer ', '');
  if (!token) {
    log.debug({ method, path }, 'No Bearer token');
    throw new UnauthorizedError('未提供 Token');
  }

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET!) as { sub: string };
    log.debug({ userId: payload.sub, method, path }, 'Authenticated');
    return payload.sub;
  } catch (err) {
    if (err instanceof jwt.TokenExpiredError) {
      log.warn({ method, path }, 'Expired JWT token');
      throw new UnauthorizedError('Token 已過期');
    }
    log.warn({ method, path, err: (err as Error).message }, 'Invalid JWT token');
    throw new UnauthorizedError('無效的 Token');
  }
}
```

---

## 全域錯誤處理

```typescript
// src/lib/error-handler.ts
import { createChildLogger } from '@/lib/logger';
import { NextResponse } from 'next/server';

const log = createChildLogger('error-handler');

export function handleApiError(err: unknown) {
  if (err instanceof AppError) {
    if (err.statusCode >= 500) {
      log.error({ err, statusCode: err.statusCode }, 'Server error');
    } else if (err.statusCode === 401 || err.statusCode === 403) {
      log.warn({ statusCode: err.statusCode, message: err.message }, 'Auth error');
    } else {
      log.info({ statusCode: err.statusCode, message: err.message }, 'Client error');
    }
    return NextResponse.json(
      { success: false, error: { code: err.code, message: err.message } },
      { status: err.statusCode },
    );
  }

  log.error({ err }, 'Unexpected error');
  return NextResponse.json(
    { success: false, error: { code: 'INTERNAL_ERROR', message: '內部伺服器錯誤' } },
    { status: 500 },
  );
}
```

---

## 日誌格式

```typescript
// ❌ 不易搜尋
logger.info(`使用者 ${userId} 建立了訂單 ${orderNumber}`);

// ✅ 結構化 key-value（pino 原生格式）
logger.info({ orderNumber, userId, totalPrice }, 'Order created');
```

**原則**：
- 使用結構化物件作為第一個參數（pino/winston 延遲序列化）
- 使用 `key: value` 結構記錄參數
- 訊息字串放在第二個參數，簡短描述事件（如 `'Order created'`、`'Payment submitted'`）

---

**適用框架**：TypeScript + Next.js (App Router) + pino
