# Wiring：Domain Service 如何接上既有 API 端點

## 核心問題

System-Actor 的綠燈階段實作了 Domain Service（例如 `StartDeploymentService.execute()`），
但這些 Service 是**獨立的業務邏輯**，不知道自己會被誰呼叫。

那麼，實作完成後，這些 Domain Service 怎麼接上 User-Actor 已經建好的 API 端點？

---

## 架構全景

```
User-Actor 建的                          System-Actor 實作的
（已存在）                                （綠燈階段完成）

┌──────────────────────────┐            ┌──────────────────────────────┐
│ API Controller           │            │ StartDeploymentService       │
│ POST /websites           │───calls───→│   .execute(website_id)       │
│ (app/api/websites.py)    │            │   （業務邏輯在這裡）           │
└──────────────────────────┘            └──────────────────────────────┘
         ↑                                         ↑
         │                                         │
    端點函式內部手動組裝                          你剛實作完這個
    （接線點在這裡）
```

---

## 本專案的接線方式：端點內部手動組裝

本專案使用**端點內部手動組裝**的模式。`Depends()` 只提供 `db` session，
Service 的組裝在端點函式內部完成。

### 接線前：`create_website` 端點（User-Actor 建的，尚未接 System-Actor 的 Service）

```python
# app/api/websites.py（User-Actor 綠燈階段建的）

@router.post("")
async def create_website(
    request: Request,
    db: Session = Depends(get_db),          # ← Depends() 只提供 db
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    body = await request.json()
    user_id, err = _authenticate(authorization)
    if err:
        return err

    # User-Actor 的 Service（建立網站，狀態設為 PROVISIONING）
    service = WebsiteService(UserRepository(db), WebsiteRepository(db))
    saved = service.create_website(
        user_id=user_id,
        name=body.get("name"),
        ...
    )

    # ← 到這裡就結束了，網站建好了但還沒開始部署
    return JSONResponse(status_code=201, content={...})
```

### 接線後：在既有端點中加入 System-Actor 的 Domain Service

```python
# app/api/websites.py（修改既有端點，不是建新端點）

from app.services.create_website.start_deployment_service import StartDeploymentService

@router.post("")
async def create_website(
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    body = await request.json()
    user_id, err = _authenticate(authorization)
    if err:
        return err

    # User-Actor 的 Service（建立網站，狀態設為 PROVISIONING）
    service = WebsiteService(UserRepository(db), WebsiteRepository(db))
    saved = service.create_website(
        user_id=user_id,
        name=body.get("name"),
        ...
    )

    # ⭐ 接線點：在既有端點內部，接上 System-Actor 的 Domain Service
    deploy_service = StartDeploymentService(
        website_repo=WebsiteRepository(db),
        website_log_repo=WebsiteLogRepository(db),
    )
    deploy_service.execute(saved.id)        # ← 建立網站後，自動觸發部署

    return JSONResponse(status_code=201, content={...})
```

**重點**：
- **沒有建立新端點** — 同一個 `@router.post("")`，同一個 `create_website` 函式
- **只是在既有端點裡面加了幾行** — 組裝 `StartDeploymentService` 並呼叫 `execute()`
- `db` 來自 `Depends(get_db)`，Repository 用 `db` 建立，Service 用 Repository 建立
- 全部在端點函式內部完成，不需要修改 `deps.py`

---

## 接線流程圖

```
POST /websites 進來
      │
      ▼
FastAPI 看到 Depends(get_db) → deps.py 的 get_db() 回傳 db session
      │
      ▼
create_website() 端點函式拿到 db
      │
      ▼
【User-Actor 的邏輯】
      service = WebsiteService(UserRepository(db), WebsiteRepository(db))
      saved = service.create_website(...)       ← 建立網站（PROVISIONING）
      │
      ▼
【System-Actor 的邏輯（接線加入的）】
      deploy_service = StartDeploymentService(
          website_repo=WebsiteRepository(db),
          website_log_repo=WebsiteLogRepository(db),
      )
      deploy_service.execute(saved.id)          ← 啟動部署（DEPLOYING）
      │
      ▼
回傳 HTTP Response
```

---

## 接線的兩個角色

| 角色 | 負責什麼 | 誰建的 |
|------|----------|--------|
| API Controller（端點函式） | 接收 HTTP 請求、手動組裝 Service、回傳 HTTP 回應 | User-Actor |
| Domain Service | 實作業務邏輯（execute 方法） | System-Actor |

**注意**：`deps.py` 只提供 `get_db()`，不需要為每個 Domain Service 新增工廠函式。

---

## 正式環境 vs 測試環境的接線差異

```
                    正式環境                          測試環境
                    (Production)                     (Behave E2E)

誰提供 db？         deps.py 的 get_db()              environment.py 的 _SessionLocal()

誰組裝 Service？    端點函式內部手動組裝               environment.py + context.services

Repository         WebsiteRepository(db)             WebsiteRepository(testcontainers_db)
Port Adapter       （如果有）真實 Adapter              FakeDNS() / FakeWordPress()
EventCollector     （如果有）真實 Event Bus            InMemoryEventCollector()

誰呼叫 Service？    API Controller（端點函式）         Step Definition（直接呼叫）
```

**核心概念**：同一個 Domain Service，兩種不同的接線方式。

- **正式環境**：端點函式用 `Depends(get_db)` 拿到 db → 手動組裝 Service → 呼叫 `execute()`
- **測試環境**：`environment.py` 用 testcontainers db 組裝 Service → 放到 `context.services` → Step Definition 直接呼叫 `execute()`

---

## 接線時機

| 階段 | 誰做 | 做什麼 |
|------|------|--------|
| User-Actor 綠燈 | User-Actor | 建立端點函式，在裡面 import 並手動組裝 Service |
| System-Actor 綠燈 | System-Actor | 實作 `service.execute()` 業務邏輯 |
| 自動接上 | 不需要額外步驟 | 端點函式已經 import 了 Service class，`execute()` 實作完就自動生效 |

**重點**：不需要額外的「接線步驟」。因為 User-Actor 建端點時就已經寫好了 `service = StartDeploymentService(...)`，System-Actor 只要把 `raise NotImplementedError` 替換成真實邏輯，一切就自動接上了。

---

## 比喻：插座與電器

```
User-Actor 做的事：
  裝好牆上的插座（API 端點函式）
  接好電線（import Service class + 手動組裝）

System-Actor 做的事：
  製造電器的內部零件（Domain Service 的 execute() 邏輯）

接線：
  電器外殼（class）早就插在插座上了
  System-Actor 只是把內部零件裝好（實作 execute()）
  零件裝好 → 電器自動能用 → 插座自動通電
```

不需要第三個人來接線，因為 User-Actor 裝插座時就已經把電器外殼插上了（`service = StartDeploymentService(...)`），只是電器裡面還是空的（`raise NotImplementedError`）。

---

## 為什麼 System-Actor 測試不需要知道 API 端點？

因為 System-Actor 測試驗證的是**電器內部零件能不能正常運作**（Domain Service 邏輯正確嗎？），
不是驗證**插座有沒有接對**（API 端點能不能正確呼叫 Service？）。

- **零件測試**（System-Actor E2E）：直接接上電源測試 → `service.execute()` + 查 DB + 查 Event
- **插座測試**（User-Actor E2E）：從插座供電測試 → HTTP API + 查 response

兩種測試各司其職，互不干涉。

---

**文件建立日期**：2025-02-15
**文件版本**：System-Actor E2E Behave BDD Version 1.0
**適用框架**：Python + Behave + SQLAlchemy + Testcontainers + FastAPI
