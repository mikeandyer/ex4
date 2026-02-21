# 00 Pre-Flight Check — Playwright + React + Vite Patterns

## Fixture 存在性檢查

### base.fixture.ts 結構檢查

```typescript
// ${FIXTURES_DIR}/base.fixture.ts 必須包含：

// 1. BddWorld class 定義
export class BddWorld {
  // 共享狀態
}

// 2. 透過 createBdd(test) 匯出裝飾器
import { createBdd } from 'playwright-bdd';
export const { Given, When, Then } = createBdd(test);
```

### 檢查項目

| 檔案 | 檢查內容 | 狀態 |
|------|---------|------|
| `${FIXTURES_DIR}/base.fixture.ts` | 檔案存在 | ✅/❌ |
| `${FIXTURES_DIR}/base.fixture.ts` | 匯出 `BddWorld` class | ✅/❌ |
| `${FIXTURES_DIR}/base.fixture.ts` | 透過 `createBdd(test)` 匯出 Given/When/Then | ✅/❌ |

## sitemap.yml 結構檢查

sitemap.yml 作為前端路由 SSOT，必須包含以下結構：

```yaml
# ${SITEMAP_SPECS_PATH}
pages:
  - name: "網站列表"
    path: /websites
    auth: required
    api_calls:
      - GET /v1/websites
    components:
      - WebsiteList
      - WebsiteCard
```

### 驗證規則

- Feature 中的 `「{page}」頁面` 必須對應 sitemap.yml 中某個 entry 的 `name`
- sitemap.yml 的 `api_calls` 中每個 endpoint 必須存在於 `${API_SPECS_PATH}`
- Feature Background 有 `用戶已登入` → 對應頁面的 `auth` 應為 `required`

---

**適用框架**：TypeScript + Playwright + playwright-bdd + React (Vite)
