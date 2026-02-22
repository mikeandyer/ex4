# 03 - Green Light: Code Patterns

## Behave 測試執行指令

```bash
# 1. 開發階段：執行特定 Feature 檔案（快速迭代）
behave ${FEATURE_DIR}/configure-dns.feature

# 2. 開發階段：執行特定 Scenario（最快）
behave ${FEATURE_DIR}/configure-dns.feature --name "設定 DNS 成功後記錄部署日誌"

# 3. 完成階段：執行所有已完成紅燈的測試（總回歸測試）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

### 紅燈確認指令

```bash
# 第零階段：執行所有非 @ignore 測試，確認 100% 失敗
behave ${FEATURE_DIR}/ --tags=~@ignore
```

---

## ORM / DBML 對齊表（SQLAlchemy 型別名稱）

| DBML 型別 | SQLAlchemy 型別 |
|-----------|----------------|
| integer | Integer |
| varchar | String |
| text | Text |
| timestamp | DateTime |
| boolean | Boolean |
| float | Float |
| decimal | Numeric |
| uuid | String(36) 或 UUID |

| DBML 約束 | SQLAlchemy 語法 |
|-----------|----------------|
| not null | `nullable=False` |
| default | `default=` 或 `server_default=` |
| unique | `unique=True` 或 `UniqueConstraint(...)` |
| primary key | `primary_key=True` |
| ref: > table.column | `ForeignKey('table.column')` |

---

## Python 實作範例

### Domain Service 實作（綠燈）

```python
# ${SRC_DIR}/services/configure_dns_service.py

class ConfigureDNSService:
    def __init__(
        self,
        website_repo: WebsiteRepository,
        deployment_repo: DeploymentRepository,
        deployment_log_repo: DeploymentLogRepository,
        dns_port: DNSPort,
        event_collector: EventCollector,
    ):
        self.website_repo = website_repo
        self.deployment_repo = deployment_repo
        self.deployment_log_repo = deployment_log_repo
        self.dns_port = dns_port
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        # 1. 查詢 Website
        website = self.website_repo.find_by_id(website_id)

        # 2. 前置條件檢查
        if website.status != "DEPLOYING":
            raise ValueError("Website 狀態必須為 DEPLOYING")

        # 3. 執行 DNS 設定
        self.dns_port.create_record(website.subdomain, ...)

        # 4. 更新狀態
        website.status = "ACTIVE"
        self.website_repo.save(website)

        # 5. 記錄日誌
        self.deployment_log_repo.save(...)

        # 6. 發送事件
        self.event_collector.emit(DomainEvent(...))
```

### 最小增量原則範例

```python
# ❌ 做太多了（測試沒要求）
class ConfigureDNSService:
    def execute(self, website_id: str) -> None:
        self._validate_rate_limit()     # 沒測試
        self._send_notification()       # 沒測試
        self._log_audit_trail()         # 沒測試
        self._configure_dns(website_id)

# ✅ 剛好夠（只實作測試要求的）
class ConfigureDNSService:
    def execute(self, website_id: str) -> None:
        self._configure_dns(website_id)
```

---

## SQLAlchemy 異常處理

### IntegrityError

```python
from sqlalchemy.exc import IntegrityError

# 檢查 Repository 操作是否正確
# 確認 commit/flush 時機
try:
    db_session.commit()
except IntegrityError:
    db_session.rollback()
    raise
```

### commit / flush 操作

```python
# flush：將變更寫入 DB（但不提交事務）
db_session.flush()

# commit：提交事務
db_session.commit()
```

---

## Behave Tag 過濾模式

```bash
# 排除 @ignore 標籤的測試
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# 只執行特定標籤
behave ${ALL_FEATURES_DIR}/ --tags=@smoke

# 組合標籤
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore --tags=@dns
```

---

## Trial-and-Error 範例流程

```
開發階段（快速迭代）：
→ behave ${FEATURE_DIR}/configure-dns.feature
  FAILED: NotImplementedError

→ 實作 ConfigureDNSService.execute() 基本邏輯
→ behave ${FEATURE_DIR}/configure-dns.feature
  FAILED: AssertionError: 預期 status 為 ACTIVE，實際為 DEPLOYING

→ 補充 website.status 更新邏輯
→ behave ${FEATURE_DIR}/configure-dns.feature
  FAILED: AssertionError: 預期至少 1 個 DeploymentCompleted 事件

→ 補充 event_collector.emit() 邏輯
→ behave ${FEATURE_DIR}/configure-dns.feature
  PASSED ✅（特定測試通過）

完成驗證（回歸測試）：
→ behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
  4 features passed, 20 scenarios passed ✅（所有測試通過，真正完成！）
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
