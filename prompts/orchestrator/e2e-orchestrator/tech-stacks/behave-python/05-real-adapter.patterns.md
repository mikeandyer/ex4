# 05 Real Adapter — Code Patterns (behave-python)

> 對應核心文件：`05-Orchestrator-Real-Adapter.core.md`

## 前置條件檔案檢查

確認以下檔案存在：

```
${HELPERS_DIR}/adapter_strategy.py       ← ABC
${HELPERS_DIR}/fake_adapter_strategy.py   ← Fake Strategy
${HELPERS_DIR}/real_adapter_strategy.py   ← Real Strategy
${ADAPTERS_DIR}/real_*.py                            ← Real Adapter 實作
```

## 測試指令

### Fake 模式回歸確認

```bash
python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture
```

### Phase A — Happy-Path 驗證（Real Adapter 模式）

```bash
# 子管線：InstallWordPressPipeline — Happy Path
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature --no-capture --name "系統完成 InstallWordPress 子管線"

# 子管線：ConfigureDNSPipeline — Happy Path
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature --no-capture --name "系統完成 ConfigureDNS 子管線"

# 頂層管線：DeploymentPipeline — Happy Path
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --no-capture --name "系統完成完整部署流程"
```

### Phase B — 所有 Scenarios 驗證（Real Adapter 模式）

```bash
# 子管線：InstallWordPressPipeline — All Scenarios
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/install-wordpress-pipeline.feature --no-capture

# 子管線：ConfigureDNSPipeline — All Scenarios
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/configure-dns-pipeline.feature --no-capture

# 頂層管線：DeploymentPipeline — All Scenarios
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/deployment-pipeline.feature --no-capture
```

### 完成驗證

```bash
# Fake 模式回歸測試
python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture

# Real Adapter 模式 — Orchestrator Features
USE_REAL_ADAPTERS=1 python3 -m behave ${ORCHESTRATOR_FEATURE_DIR}/ --no-capture

# Real Adapter 模式 — 全部 Features（完整回歸）
USE_REAL_ADAPTERS=1 python3 -m behave ${ALL_FEATURES_DIR}/ --tags="~@ignore" --no-capture
```

## Docker/Testcontainers 相關

### Docker 網路拓撲問題

```python
# 確認 RealDocker 收到的 mysql_network_port 是 MySQL Testcontainer 的實際 mapped port
# WordPress 容器透過 host.docker.internal:{port} 連 MySQL
```

### 操作時序問題

```python
# 確認 RealDocker.check_http() 有足夠的重試次數和間隔
# Real 模式下容器啟動較慢，需要重試
```

### set_available() 一致性

```python
# Real Adapter 的 _available_override 邏輯
class RealInfrastructure(InfrastructurePort):
    def __init__(self):
        self._available_override = None

    def set_available(self, available: bool):
        self._available_override = available

    def is_available(self) -> bool:
        if self._available_override is not None:
            return self._available_override
        # 真實檢查邏輯
        ...
```

### 資源清理順序

```python
# RealAdapterStrategy.cleanup_scenario() 的清理順序
# 先 Docker → 再 DNS → 再 Nginx → 最後 MySQL
```

### 環境變數載入

```python
# RealAdapterStrategy.setup() 中使用 load_dotenv()
from dotenv import load_dotenv

class RealAdapterStrategy(AdapterStrategy):
    def setup(self):
        load_dotenv()
        ...
```

## uvicorn 啟動（Real Adapter 模式整合測試用）

```bash
# 如果整合測試需要真實 HTTP server
USE_REAL_ADAPTERS=1 uvicorn app.main:app --port 8000
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
**前置階段**：System-Actor 05-Infrastructure-Tech-Stack-Discovery + 06-Real-Adapter
