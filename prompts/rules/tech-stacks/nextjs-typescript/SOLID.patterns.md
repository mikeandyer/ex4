# SOLID 設計原則 — Next.js TypeScript Code Patterns

> 對應核心規範：`../../SOLID設計原則.core.md`

---

## S - Single Responsibility Principle（單一職責原則）

```typescript
// ❌ Route Handler 做太多事
// src/app/api/orders/route.ts
export async function POST(request: Request) {
  const body = await request.json();
  // 驗證權限
  const token = request.headers.get('Authorization');
  if (!token) throw new Error('Unauthorized');
  // 驗證內容
  if (body.quantity < 1) throw new Error('Invalid quantity');
  // 儲存資料
  await prisma.order.create({ data: body });
  // 發送通知
  await sendEmail(body.userId);
}

// ✅ 職責分離
// src/app/api/orders/route.ts
export async function POST(request: Request) {
  const userId = await authenticate(request);
  const body = await request.json();
  const result = await orderService.createOrder(userId, body);
  return NextResponse.json(result, { status: 201 });
}

// src/services/order-service.ts
export class OrderService {
  constructor(
    private orderRepo: OrderRepository,
    private notificationService: NotificationService,
  ) {}

  async createOrder(userId: string, data: CreateOrderInput) {
    const order = await this.orderRepo.save({ userId, ...data });
    await this.notificationService.notify(userId);
    return order;
  }
}
```

---

## D - Dependency Inversion Principle（依賴反轉原則）

```typescript
// ✅ Service 透過建構子注入 Repository
// src/services/lesson-progress-service.ts
export class LessonProgressService {
  constructor(
    private lessonProgressRepo: LessonProgressRepository,
    private journeySubscriptionRepo: JourneySubscriptionRepository,
  ) {}

  async updateProgress(userId: string, lessonId: number, progress: number) {
    const subscription = await this.journeySubscriptionRepo.findByUser(userId);
    if (!subscription) {
      throw new SubscriptionNotFoundError();
    }
    // ...
  }
}
```
