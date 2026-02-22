# Architecture — 產出程式碼架構（SSOT）

> **目的**：定義各 Actor 產出的程式碼放在哪一層、哪個目錄。
> 所有 Prompt（02-Red-Light、03-Green-Light、Handlers）統一參照此文件。

---

## 產出程式碼分層

| Layer | 目錄 | 說明 | 產出 Actor |
|-------|------|------|-----------|
| **Layer 1: API Route Handler** | `${SRC_DIR}/app/api/<resource>/route.ts` | HTTP 端點、Request 解析、Response 格式化 | API-Actor |
| **Layer 2: Domain Service** | `${SRC_DIR}/services/<resource-domain>/<service-name>-service.ts` | 業務邏輯、驗證、編排 | System-Actor |
| **Layer 2U: UseCase** | `${SRC_DIR}/usecases/<usecase-name>.ts` | API Route 與 Domain Services 之間的統一中介層：接收 route.ts 傳入的參數，呼叫一個或多個 Domain Services（含條件分支），回傳結果。每個 API 端點操作對應一個 UseCase。 | UseCase-Actor |
| **Layer 3a: Repository** | `${SRC_DIR}/repositories/<name>-repository.ts` | 資料存取層，封裝 Prisma 操作 | System-Actor（紅燈） |
| **Layer 3b: Port + Adapter** | `${SRC_DIR}/ports/<capability>/` | 外部服務界面 + 實作 | System-Actor |
| **Layer 4: Prisma Schema** | `${PRISMA_SCHEMA_PATH}` | 資料模型定義（ORM SSOT） | 00-Migration |
| **Frontend** | `${SRC_DIR}/app/`, `${SRC_DIR}/components/` | 頁面、元件、前端邏輯 | Frontend-Actor |

---

## 各 Actor 產出對照表

### API-Actor（測試 HTTP API）

| 產出物 | 路徑 | 說明 |
|--------|------|------|
| API Route Handler | `${SRC_DIR}/app/api/<resource>/route.ts` | 綠燈階段實作 HTTP 端點 |
| API Route Handler（子資源） | `${SRC_DIR}/app/api/<resource>/[id]/<sub>/route.ts` | 巢狀路由 |

### System-Actor（測試 Domain Service）

| 產出物 | 路徑 | 說明 |
|--------|------|------|
| Domain Service | `${SRC_DIR}/services/<service-name>.ts` | 紅燈：骨架 + `throw new Error('Not implemented')`；綠燈：實作 |
| Repository | `${SRC_DIR}/repositories/<name>-repository.ts` | 紅燈階段建立（封裝 Prisma 操作） |
| Port 介面 | `${SRC_DIR}/ports/<capability>/<name>-port.ts` | 外部服務界面定義 |
| Real Adapter | `${SRC_DIR}/ports/<capability>/real-<name>.ts` | 正式環境實作 |
| Fake Adapter | `${SRC_DIR}/ports/<capability>/fake-<name>.ts` | 測試用假實作 |

### UseCase-Actor（測試 UseCase 委派邏輯）

| 產出物 | 路徑 | 說明 |
|--------|------|------|
| UseCase | `${SRC_DIR}/usecases/<usecase-name>.ts` | 每個 API 端點操作一個 UseCase。呼叫一個或多個 Domain Services（含條件分支），不直接操作 DB |

> UseCase-Actor **不產出** Repository、Port、Model、route.ts。它重用 System-Actor 已建立的一切。
> **Always UseCase**：無論 API 端點對應一個或多個 Domain Services，一律透過 UseCase 層。route.ts 永遠只呼叫 UseCase，不直接呼叫 Domain Service。
> **UseCase 直接測試**：UseCase-Actor 的 E2E 測試直接呼叫 UseCase.execute()，驗證委派邏輯和 Service 呼叫。API 接線（route.ts → UseCase）由 API-Actor 負責。

### Frontend-Actor（測試 UI/UX）

| 產出物 | 路徑 | 說明 |
|--------|------|------|
| 頁面 | `${SRC_DIR}/app/<route>/page.tsx` | Next.js 頁面元件 |
| 元件 | `${SRC_DIR}/components/<name>.tsx` | React UI 元件 |
| Page Object | `${FIXTURES_DIR}/page-objects/<name>.ts` | Playwright 測試用 Page Object |

---

## Ports 目錄結構

Port 介面、Real Adapter、Fake Adapter 共置於同一個 capability 目錄下：

```
${SRC_DIR}/ports/
└── <capability>/          # 例如 stripe/, email/, storage/
    ├── <name>-port.ts     # Port 介面（abstract class 或 interface）
    ├── real-<name>.ts     # Production adapter
    └── fake-<name>.ts     # Test adapter（fake）
```

---

## 目前目錄結構（Current Directory Structure）

> 以下為專案目前的實際目錄結構。
> `(planned)` 表示架構已定義但尚未建立的目錄。
> API routes 僅列舉代表性範例，完整清單見 `${SRC_DIR}/app/api/`。

```
ex4-wprebuild/                          # 專案根目錄
├── docker-compose.yml
├── test-config.toml                    # 測試環境設定
├── prompts/                            # Prompt 系統
│   ├── config.toml                     # 所有 Actor 變數的 SSOT
│   ├── rules/                          # 編碼規範
│   ├── system-actor/
│   │   ├── e2e-system-actor/           # System-Actor BDD prompts
│   │   │   ├── 00~06-*.core.md
│   │   │   ├── handlers/              # Step Definition handlers
│   │   │   └── tech-stacks/
│   │   │       └── cucumber-nextjs/   # 技術棧 patterns
│   │   └── discovery-and-formulation/
│   ├── api-actor/
│   │   ├── e2e-api-actor/              # API-Actor BDD prompts
│   │   │   ├── 00~05-*.core.md
│   │   │   ├── handlers/
│   │   │   └── tech-stacks/
│   │   │       └── cucumber-nextjs/
│   │   └── discovery-and-formulation/
│   ├── usecase-actor/
│   │   ├── e2e-usecase-actor/          # UseCase-Actor BDD prompts
│   │   │   ├── 00~05-*.core.md
│   │   │   ├── handlers/
│   │   │   └── tech-stacks/
│   │   │       └── cucumber-nextjs/
│   │   └── discovery-and-formulation/
│   └── frontend-actor/
│       ├── e2e-frontend/               # Frontend-Actor BDD prompts
│       │   ├── 00~07-*.core.md
│       │   ├── handlers/
│       │   └── tech-stacks/
│       │       └── cucumber-playwright-nextjs/
│       └── discovery-and-formulation/
│
├── specs/                              # BDD 規格與測試
│   ├── architecture.md                 # ← 本文件（產出程式碼架構 SSOT）
│   ├── api.yml                         # API 規範 SSOT
│   ├── erm.dbml                        # Entity-Relationship DBML（Schema SSOT）
│   └── features/
│       ├── api-endpoint/               # User/System-Actor feature files
│       │   ├── posts/                  #   每個 resource 一個目錄
│       │   │   ├── *.feature
│       │   │   └── internal-logic.md   #   Domain Service 行為描述
│       │   ├── pages/
│       │   ├── comments/
│       │   ├── categories/
│       │   ├── tags/
│       │   ├── users/
│       │   ├── media/
│       │   └── ...                     #   （共 ~40 個 resource 目錄）
│       ├── frontend/                   # Frontend-Actor feature files
│       │   ├── dashboard/              #   (planned) Admin Dashboard features
│       │   │   ├── es.md               #     Event Storming 規格
│       │   │   ├── dashboard-home.feature
│       │   │   ├── posts-list.feature
│       │   │   ├── post-edit.feature
│       │   │   ├── media-library.feature
│       │   │   ├── comments.feature
│       │   │   └── ...
│       │   └── page-builder/
│       ├── steps/                      # Step Definitions（各 Actor 獨立，不跨 Actor 共用）
│       │   ├── api-actor/              # API-Actor: HTTP API 測試步驟
│       │   │   ├── aggregate-given/    #   HTTP 測試前置 DB 狀態設定
│       │   │   ├── commands/           #   HTTP 寫操作（POST / PUT / DELETE）
│       │   │   ├── query/              #   HTTP 讀操作（GET）
│       │   │   ├── common-then/        #   HTTP 成功 / 失敗斷言
│       │   │   └── readmodel-then/     #   HTTP 回應 JSON 斷言
│       │   ├── system-actor/           # System-Actor: Domain Service 測試步驟
│       │   │   ├── aggregate-given/    #   Domain 測試前置 DB 狀態設定
│       │   │   ├── aggregate-then/     #   DB 狀態斷言（Prisma 直接查詢）
│       │   │   └── commands/           #   Domain Service 直接呼叫
│       │   ├── frontend-actor/         # Frontend-Actor: Playwright UI 測試步驟
│       │   │   ├── actions/            #   Playwright UI 互動
│       │   │   ├── navigation/         #   Playwright 頁面導航
│       │   │   ├── page_setup/         #   頁面初始化設定
│       │   │   ├── state_then/         #   UI 狀態斷言
│       │   │   └── visual_then/        #   視覺斷言
│       │   └── usecase-actor/          # UseCase-Actor: UseCase 委派測試步驟
│       └── support/                    # 測試基礎設施
│           ├── world.ts
│           ├── hooks.ts
│           ├── database/               #   DB Strategy（Testcontainers 等）
│           ├── deployment/             #   Deployment Strategy
│           └── types/
│
└── wpnext/                             # Next.js 應用程式（${NEXTJS_ROOT}）
    ├── package.json
    ├── next.config.ts
    ├── cucumber.js                     # Cucumber-js 設定
    ├── tsconfig.json
    ├── docker-compose.yml
    ├── prisma.config.ts
    ├── prisma/                         # Layer 4: Prisma Schema
    │   ├── schema.prisma               #   資料模型 SSOT
    │   └── migrations/
    │       ├── 2026..._create_initial_cms_schema/
    │       ├── 2026..._add_full_cms_schema/
    │       └── 2026..._add_widget_types_url_details_cache.../
    └── src/                            # ${SRC_DIR}
        ├── generated/
        │   └── prisma/                 #   Prisma Client 自動產生
        │       ├── client.ts
        │       ├── models.ts
        │       ├── enums.ts
        │       └── models/             #   每個 Model 一個 .ts
        ├── lib/                        # 共用工具
        │   ├── prisma.ts               #   Prisma Client singleton
        │   ├── auth.ts
        │   └── posts.ts
        ├── components/                 # Frontend: React 元件
        │   └── page-builder/
        │       └── PageBuilderEditor.tsx
        ├── app/                        # Next.js App Router
        │   ├── layout.tsx
        │   ├── page.tsx
        │   ├── login/page.tsx
        │   ├── (dashboard)/            # (planned) Admin Dashboard — 管理後台 Route Group
        │   │   ├── layout.tsx          #   共用 Shell（側邊欄 + 頂部欄）
        │   │   ├── dashboard/          #   主控台（At-a-Glance）
        │   │   │   └── page.tsx
        │   │   ├── posts/              #   文章管理
        │   │   │   ├── page.tsx        #   文章列表
        │   │   │   ├── new/page.tsx    #   新增文章
        │   │   │   └── [id]/edit/page.tsx
        │   │   ├── pages/              #   頁面管理
        │   │   │   ├── page.tsx        #   頁面列表
        │   │   │   ├── new/page.tsx
        │   │   │   └── [id]/edit/page.tsx
        │   │   ├── media/page.tsx      #   媒體庫
        │   │   ├── comments/page.tsx   #   留言管理
        │   │   ├── appearance/         #   外觀
        │   │   │   ├── themes/page.tsx
        │   │   │   ├── menus/page.tsx
        │   │   │   └── widgets/page.tsx
        │   │   ├── plugins/page.tsx    #   外掛
        │   │   ├── users/page.tsx      #   使用者管理
        │   │   └── settings/page.tsx   #   設定
        │   ├── pages/[id]/edit/page.tsx  # Page Builder（區塊編輯器）
        │   └── api/                    # Layer 1: API Route Handlers
        │       ├── posts/
        │       │   ├── route.ts        #   GET (list) / POST (create)
        │       │   └── [id]/
        │       │       ├── route.ts    #   GET / PUT / DELETE
        │       │       ├── revisions/
        │       │       ├── autosaves/
        │       │       └── restore/
        │       ├── pages/              #   同 posts 結構
        │       ├── comments/
        │       ├── categories/
        │       ├── tags/
        │       ├── users/
        │       ├── media/
        │       ├── blocks/
        │       ├── navigations/
        │       ├── templates/
        │       ├── template-parts/
        │       ├── plugins/
        │       ├── themes/
        │       ├── settings/
        │       ├── font-families/
        │       └── ...                 #   （共 37 個 resource）
        ├── usecases/                  # Layer 2U: UseCases (planned)
        ├── services/                   # Layer 2: Domain Services (planned)
        ├── repositories/               # Layer 3a: Repositories (planned)
        ├── ports/                      # Layer 3b: Ports + Adapters (planned)
        │   └── <capability>/
        │       ├── <name>-port.ts
        │       ├── real-<name>.ts
        │       └── fake-<name>.ts
        └── types/                      # 額外 TypeScript 型別 (planned)
```

---

## 命名對照規則

> 上方「產出程式碼分層」使用 `<placeholder>` 表示路徑中的可替換部分。
> 以下定義每個 placeholder 的來源與轉換規則，使路徑可由既有 SSOT 機械式推導。

| Placeholder | 來源 | 轉換規則 | 範例 |
|-------------|------|----------|------|
| `<resource>` | feature file 目錄名 | 直接使用（kebab-case） | `application-passwords` → `app/api/application-passwords/route.ts` |
| `<resource-domain>` | feature file 目錄名或 domain 名稱 | 直接使用（kebab-case） | `application-passwords` → `services/application-passwords/` |
| `<service-name>` | `domain-services-registry.yml` 的 `name` 欄位 | 直接使用（kebab-case）+ `-service` 後綴 | `list-application-passwords` → `services/application-passwords/list-application-passwords-service.ts` |
| `<usecase-name>` | orchestrator feature 對應的 API 端點操作名稱 | 直接使用（kebab-case） | `create-post` → `usecases/create-post.ts` |
| `<name>-repository` | resource 名稱 | 直接使用（kebab-case） | `application-passwords` → `repositories/application-passwords-repository.ts` |
| `<capability>` | 外部服務類型 | 直接使用（kebab-case） | `email` → `ports/email/` |
| `<name>-port` | capability 下的服務名稱 | 直接使用（kebab-case） | `smtp` → `ports/email/smtp-port.ts` |

### TypeScript Class 命名

| 來源（kebab-case） | Class 名稱 | 規則 |
|---------------------|-----------|------|
| `list-application-passwords` | `ListApplicationPasswordsService` | PascalCase + `Service` 後綴 |
| `application-passwords-repository` | `ApplicationPasswordsRepository` | PascalCase + `Repository` 後綴 |
| `create-post` | `CreatePostUseCase` | PascalCase + `UseCase` 後綴 |

### 推導公式

```
Domain Service 路徑 = ${SRC_DIR}/services/ + resource-domain + / + registry.yml name + -service.ts
API Route 路徑      = ${SRC_DIR}/app/api/  + feature 目錄名  + /route.ts
Repository 路徑     = ${SRC_DIR}/repositories/ + resource 名  + -repository.ts
UseCase 路徑        = ${SRC_DIR}/usecases/ + usecase name  + .ts
```

> **依賴來源**：具體名稱來自 `domain-services-registry.yml`（Domain Service）與 feature file 目錄結構（API Resource）；
> 路徑模式來自本文件。兩者組合即可推導任何產出檔案的完整路徑。

---

## 關鍵原則

1. **無 `app/models/` 目錄**：Prisma Schema 即是 Model SSOT，不需要額外的 model 層
2. **Prisma Schema 是 ORM SSOT**：所有資料結構定義在 `prisma/schema.prisma`
3. **Ports 共置 Adapters**：Port 介面、Real/Fake Adapter 放在同一目錄
4. **Service 不直接使用 Prisma**：透過 Repository 封裝資料存取
5. **UseCase 不直接操作 DB**：透過注入的 Domain Services 間接操作
6. **Always UseCase**：API Route Handler 永遠呼叫 UseCase，不直接呼叫 Domain Service。無論對應一個或多個 Domain Services，一律透過 UseCase 層
7. **TypeScript 型別定義**：如需額外型別，放在 `${SRC_DIR}/types/`
8. **路徑變數定義**：所有路徑變數定義在 `prompts/config.toml`

---

**文件建立日期**：2026-02-21
**文件版本**：Architecture SSOT Version 1.0
