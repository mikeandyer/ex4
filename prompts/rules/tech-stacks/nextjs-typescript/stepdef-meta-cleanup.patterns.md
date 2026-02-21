# Meta 註記清理規範 — Next.js TypeScript Code Patterns

> 對應核心規範：`../../StepDef-Meta註記清理規範.core.md`

---

## 範例

**重構前：**
```typescript
Given('用戶 "{string}" 在課程 {int} 的進度為 {int}%，狀態為 "{string}"',
  async function (this: CustomWorld, userName: string, lessonId: number, progress: number, status: string) {
    /**
     * TODO: [事件風暴部位: Aggregate - LessonProgress]
     * TODO: 參考 Aggregate-Given-Handler.md 實作
     */
    const prisma = this.prisma;

    // 狀態映射
    const statusMapping: Record<string, string> = { ... };
    const dbStatus = statusMapping[status] ?? status;

    await prisma.lessonProgress.create({
      data: { userId: this.ids.get(userName)!, lessonId, progress, status: dbStatus },
    });
  },
);
```

**重構後：**
```typescript
Given('用戶 "{string}" 在課程 {int} 的進度為 {int}%，狀態為 "{string}"',
  async function (this: CustomWorld, userName: string, lessonId: number, progress: number, status: string) {
    const prisma = this.prisma;

    // 狀態映射（中文 → 英文 enum）
    const statusMapping: Record<string, string> = { ... };
    const dbStatus = statusMapping[status] ?? status;

    await prisma.lessonProgress.create({
      data: { userId: this.ids.get(userName)!, lessonId, progress, status: dbStatus },
    });
  },
);
```
