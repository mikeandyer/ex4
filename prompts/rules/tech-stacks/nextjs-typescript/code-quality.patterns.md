# 程式碼品質規範 — Next.js TypeScript Code Patterns

> 對應核心規範：`../../程式碼品質規範.core.md`

---

## Early Return 原則

```typescript
// ❌ 深層巢狀
async function process(data: Input | null) {
  if (data) {
    if (data.isValid()) {
      if (data.hasPermission()) {
        return processData(data);
      } else {
        throw new ForbiddenError();
      }
    } else {
      throw new ValidationError();
    }
  } else {
    throw new NotFoundError();
  }
}

// ✅ Early return
async function process(data: Input | null) {
  if (!data) throw new NotFoundError();
  if (!data.isValid()) throw new ValidationError();
  if (!data.hasPermission()) throw new ForbiddenError();

  return processData(data);
}
```

---

## 靜態屬性優化

```typescript
// ❌ 每次調用都創建
class Service {
  process(status: string) {
    const mapping: Record<string, string> = { A: '狀態A', B: '狀態B' }; // 每次都創建
    return mapping[status];
  }
}

// ✅ 類別靜態屬性
class Service {
  private static readonly STATUS_MAPPING: Record<string, string> = {
    A: '狀態A',
    B: '狀態B',
  };

  process(status: string) {
    return Service.STATUS_MAPPING[status];
  }
}
```

---

## 命名清晰化

```typescript
// ❌ 不清楚的命名
function process(data: Record<string, unknown>) {
  const result = data['id'];
  return result;
}

// ✅ 清晰的命名
function extractUserIdFromContext(contextData: Record<string, unknown>): string {
  const userId = contextData['user_id'] as string;
  return userId;
}
```

---

## DRY 原則（Don't Repeat Yourself）

```typescript
// ❌ 重複的驗證邏輯
class LessonService {
  async updateProgress(userId: string, ...) {
    const subscription = await this.repo.findByUser(userId);
    if (!subscription) throw new SubscriptionNotFoundError();
    // ...
  }

  async submitAssignment(userId: string, ...) {
    const subscription = await this.repo.findByUser(userId);
    if (!subscription) throw new SubscriptionNotFoundError();
    // ...
  }
}

// ✅ 提取共用方法
class LessonService {
  private async validateSubscription(userId: string) {
    const subscription = await this.subscriptionRepo.findByUser(userId);
    if (!subscription) throw new SubscriptionNotFoundError();
    return subscription;
  }

  async updateProgress(userId: string, ...) {
    const subscription = await this.validateSubscription(userId);
    // ...
  }

  async submitAssignment(userId: string, ...) {
    const subscription = await this.validateSubscription(userId);
    // ...
  }
}
```
