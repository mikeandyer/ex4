# 00 Pre-Flight Check — Code Patterns (cucumber-nextjs)

> 對應核心文件：`00-Orchestrator-Pre-Flight-Check.core.md`

## 檔案路徑參考

```
app/services/**/*.ts              ← Domain Services
app/api/**/route.ts               ← API Route Handlers（Next.js App Router）
${HELPERS_DIR}/fake-*.ts          ← Fake 實作
${WORLD_PATH}                     ← World 物件定義（CustomWorld）
${ALL_FEATURES_DIR}/support/hooks.ts ← cucumber-js hooks（Before/After）
```

## World 物件接線檢查

確認 `support/world.ts` 或 `support/hooks.ts` 中的接線是否完備：

```typescript
// ${ALL_FEATURES_DIR}/support/world.ts 中的 this.services 接線範例
this.services.startDeployment = new StartDeploymentService(...);
this.services.provisionInfrastructure = new ProvisionInfrastructureService(...);

// this.external 的 Fake 實例化範例
this.external.infrastructure = new FakeInfrastructure();
this.external.wordpress = new FakeWordPress();

// this.repos 的 Repository 實例化範例
this.repos.website = new WebsiteRepository(this.prisma);
```

## API Route Handler 檢查範例

```typescript
// app/api/v1/websites/route.ts
export async function GET(request: NextRequest) { ... }
export async function POST(request: NextRequest) { ... }

// app/api/v1/websites/[websiteId]/route.ts
export async function GET(request: NextRequest, { params }: { params: { websiteId: string } }) { ... }
```

## 測試執行指令

```bash
# 本階段不執行測試，僅做分析
# 以下指令供後續階段參考：
npx cucumber-js ${ORCHESTRATOR_FEATURE_DIR}/*.feature
```

## Fake 方法檢查範例

```typescript
// 確認 Fake 類別具有 Given 步驟需要的方法
class FakeInfrastructure implements InfrastructurePort {
  async setStatus(websiteId: string, status: string): Promise<void> {
    // ...
  }
}

class FakeWordPress implements WordPressPort {
  async setDbStatus(subdomain: string, status: string): Promise<void> {
    // ...
  }
}
```

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
