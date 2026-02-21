# 程式架構規範 — Next.js TypeScript Code Patterns

> 對應核心規範：`../../程式架構規範.core.md`

---

## 檔案組織結構

### 應用程式程式碼目錄結構（範例）

```
src/
├── app/                       # Next.js App Router
│   ├── layout.tsx
│   ├── page.tsx
│   └── api/                   # API Route Handlers (Controllers)
│       ├── orders/
│       │   └── route.ts       # POST /api/orders, GET /api/orders
│       └── products/
│           ├── route.ts       # GET /api/products
│           └── [id]/
│               └── route.ts   # GET /api/products/:id
├── services/                  # Business Logic Services
│   ├── order-service.ts
│   └── inventory-service.ts
├── repositories/              # Data Access Layer (Prisma)
│   ├── order-repository.ts
│   └── product-repository.ts
├── lib/                       # 核心工具和配置
│   ├── prisma.ts             # Prisma Client singleton
│   ├── auth.ts               # 認證相關
│   └── errors.ts             # 自訂錯誤類別
└── types/                     # TypeScript 型別定義
    ├── order.ts
    └── product.ts
```

### Prisma Schema（對應 Layer 4: Model）

```
prisma/
└── schema.prisma              # Prisma ORM Model 定義（SSOT）
```

### Domain 程式碼放在 src/ 正下方

```typescript
// ✅ 所有業務相關的程式碼都放在 src/ 的對應目錄下
src/app/api/orders/route.ts              // 訂單 API Route Handler
src/services/order-service.ts            // 訂單業務邏輯
src/types/order.ts                       // 訂單型別定義
src/repositories/order-repository.ts     // 訂單 Repository（紅燈階段已建立）
prisma/schema.prisma                     // 資料模型（紅燈階段已建立）
```

---

## Layer 1: Controller / API Route Handlers

```typescript
// src/app/api/orders/route.ts
import { NextResponse } from 'next/server';
import { authenticate } from '@/lib/auth';
import { OrderService } from '@/services/order-service';
import { OrderRepository } from '@/repositories/order-repository';
import { prisma } from '@/lib/prisma';

export async function POST(request: Request) {
  // 認證
  const userId = await authenticate(request);

  // 解析 request
  const body = await request.json();

  // 呼叫 service（業務邏輯在這裡）
  const orderRepo = new OrderRepository(prisma);
  const service = new OrderService(orderRepo);
  const order = await service.createOrder(userId, body);

  // 返回 response
  return NextResponse.json(
    { success: true, data: { order_id: order.id, status: 'created' } },
    { status: 201 },
  );
}
```

---

## Layer 2: Service

```typescript
// src/services/order-service.ts
import { OrderRepository } from '@/repositories/order-repository';
import { ProductRepository } from '@/repositories/product-repository';

export class OrderService {
  constructor(
    private orderRepo: OrderRepository,
    private productRepo: ProductRepository,
  ) {}

  async createOrder(userId: string, input: { productId: string; quantity: number }) {
    // 業務規則：檢查商品是否存在
    const product = await this.productRepo.findById(input.productId);
    if (!product) {
      throw new ProductNotFoundError();
    }

    // 業務規則：檢查庫存是否足夠
    if (product.stock < input.quantity) {
      throw new InsufficientStockError();
    }

    // 業務邏輯：創建訂單
    const order = await this.orderRepo.save({
      userId,
      productId: input.productId,
      quantity: input.quantity,
    });

    // 業務邏輯：扣減庫存
    await this.productRepo.updateStock(input.productId, product.stock - input.quantity);

    return order;
  }
}
```

---

## Layer 3: Repository

```typescript
// src/repositories/order-repository.ts
import { PrismaClient } from '@prisma/client';

export class OrderRepository {
  constructor(private prisma: PrismaClient) {}

  async findById(orderId: string) {
    return this.prisma.order.findUnique({ where: { id: orderId } });
  }

  async findByUser(userId: string) {
    return this.prisma.order.findMany({ where: { userId } });
  }

  async save(data: { userId: string; productId: string; quantity: number }) {
    return this.prisma.order.create({ data });
  }
}
```

---

## 依賴注入範例

### 在生產環境

```typescript
// src/app/api/orders/route.ts
import { prisma } from '@/lib/prisma';
import { OrderRepository } from '@/repositories/order-repository';
import { ProductRepository } from '@/repositories/product-repository';
import { OrderService } from '@/services/order-service';

// 使用真實的 Prisma Client（連接 PostgreSQL）
const orderRepo = new OrderRepository(prisma);
const productRepo = new ProductRepository(prisma);
const service = new OrderService(orderRepo, productRepo);
```

### 在測試環境

```typescript
// specs/features/support/world.ts 或 step definitions 中
import { prisma } from '@/lib/prisma';
import { OrderRepository } from '@/repositories/order-repository';
import { OrderService } from '@/services/order-service';

// E2E 測試也使用真實的 Prisma Client（透過 Testcontainers）
const orderRepo = new OrderRepository(testPrisma);
const service = new OrderService(orderRepo, productRepo);
```

---

## 檔案創建順序

```
步驟 1: 創建 types (如果需要)
→ src/types/order.ts
→ 定義 Request/Response 的 TypeScript 型別

步驟 2: 創建 services
→ src/services/order-service.ts
→ 實作業務邏輯

步驟 3: 創建 API Route Handlers
→ src/app/api/orders/route.ts
→ 定義路由和 HTTP 處理

步驟 4: 不需要手動註冊路由
→ Next.js App Router 自動根據檔案結構註冊路由
```

---

## 常見錯誤

### 業務邏輯寫在 Route Handler

```typescript
// ❌ 錯誤
export async function POST(request: Request) {
  const product = await prisma.product.findUnique({ where: { id: productId } });
  if (product.stock < quantity) {  // 業務邏輯不應在 Route Handler
    return NextResponse.json({ error: '庫存不足' }, { status: 400 });
  }
}
```

```typescript
// ✅ 正確
export async function POST(request: Request) {
  const service = new OrderService(orderRepo, productRepo);
  return NextResponse.json(await service.createOrder(...));  // 業務邏輯在 Service
}
```

### Service 直接操作資料庫

```typescript
// ❌ 錯誤
class OrderService {
  async createOrder() {
    await prisma.order.create({ ... });  // Service 不應直接使用 Prisma
  }
}
```

```typescript
// ✅ 正確
class OrderService {
  constructor(private repository: OrderRepository) {}

  async createOrder() {
    await this.repository.save({ ... });  // 透過 Repository
  }
}
```

---

**適用框架**：TypeScript + Next.js (App Router) + Prisma
