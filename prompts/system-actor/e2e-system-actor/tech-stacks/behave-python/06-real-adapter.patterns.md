# 06 Real Adapter — Code Patterns (Behave + Python)

> 本文件包含 06-System-Real-Adapter 的框架特定程式碼範例、工具命令與檔案路徑慣例。
> 核心方法論請參閱：`../../06-System-Real-Adapter.core.md`

---

## AdapterStrategy ABC

```python
class AdapterStrategy(ABC):
    @abstractmethod
    def setup(self) -> None: ...
    @abstractmethod
    def create_externals(self) -> SimpleNamespace: ...
    @abstractmethod
    def cleanup_scenario(self, externals: SimpleNamespace) -> None: ...
    @abstractmethod
    def teardown(self) -> None: ...
```

---

## SimpleNamespace 用法

`create_externals()` 回傳 `SimpleNamespace`，將所有 adapter 實例掛載在上面：

```python
from types import SimpleNamespace

def create_externals(self) -> SimpleNamespace:
    return SimpleNamespace(
        mysql=self._mysql,
        docker=self._docker,
        wordpress=self._wordpress,
        # ...
    )
```

---

## Strategy Factory（resolve_adapter_strategy）

```python
def resolve_adapter_strategy() -> AdapterStrategy:
    """根據環境變數選擇具體 Strategy。if/else 只出現在這裡。"""
    mode = os.environ.get("ADAPTER_STRATEGY", "fake")
    registry = {
        "fake": FakeAdapterStrategy,
        "real": RealAdapterStrategy,
        # 未來擴展：只需在此新增一行，environment.py 零修改
        # "gke": GKEAdapterStrategy,
        # "staging": StagingAdapterStrategy,
    }
    cls = registry.get(mode)
    if not cls:
        raise ValueError(f"Unknown adapter strategy: {mode}")
    return cls()
```

---

## environment.py 生命週期 Hooks

```python
from helpers.strategy_factory import resolve_adapter_strategy

# before_all()
_adapter_strategy = resolve_adapter_strategy()
_adapter_strategy.setup()

# before_scenario()
context.external = _adapter_strategy.create_externals()

# after_scenario()
_adapter_strategy.cleanup_scenario(context.external)

# after_all()
_adapter_strategy.teardown()
```

**OCP 保證**：新增 Strategy 時，只需建立新類別 + 在 `strategy_factory.py` 的 registry 新增一行。`environment.py` 永遠不需修改。

---

## 環境變數切換模式

```bash
# Fake 模式（預設）
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# Real Adapter 模式
ADAPTER_STRATEGY=real behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# 逐一 Feature 驗證（Real 模式）
ADAPTER_STRATEGY=real behave ${FEATURE_DIR}/<feature1>.feature
ADAPTER_STRATEGY=real behave ${FEATURE_DIR}/<feature2>.feature
```

### os.environ.get 模式

```python
mode = os.environ.get("ADAPTER_STRATEGY", "fake")
```

---

## 完成驗證命令

```bash
# Fake 模式回歸測試
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# Real Adapter 模式
ADAPTER_STRATEGY=real behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

兩種模式都必須 100% 通過。

---

## Real Adapter Python 類別結構

```python
# app/adapters/real_<port_name>.py

class Real<PortName>:
    def __init__(self, host: str, port: int, ...):
        self._host = host
        self._port = port
        self._available_override = None
        self._created_resources = []

    # --- Port Interface 方法 ---
    def is_available(self) -> bool:
        if self._available_override is not None:
            return self._available_override
        # 真實連線檢查
        ...

    def some_method(self, arg: str) -> dict:
        # 真實實作
        ...

    # --- 測試支援方法 ---
    def set_available(self, available: bool) -> None:
        self._available_override = available

    def cleanup(self) -> None:
        for resource in self._created_resources:
            # 清理真實資源
            ...
        self._created_resources.clear()
        self._available_override = None
```

---

## 檔案路徑慣例

### Real Adapter 檔案

```
app/adapters/real_*.py
```

例如：
- `app/adapters/real_mysql.py`
- `app/adapters/real_docker.py`
- `app/adapters/real_wordpress.py`

### Strategy Pattern 檔案

```
specs/features/helpers/adapter_strategy.py      — AdapterStrategy ABC
specs/features/helpers/fake_adapter_strategy.py  — FakeAdapterStrategy
specs/features/helpers/real_adapter_strategy.py  — RealAdapterStrategy
specs/features/helpers/strategy_factory.py       — Strategy Factory (registry)
```

### 測試輔助檔案

```
specs/features/helpers/
```

---

## requirements.txt 更新

從 `${INFRA_DECISION_PATH}` 收集所有 Real Port 的 Python 套件，新增到 `requirements.txt`：

```
# Real Adapter 套件（由 05 階段決策，06 階段新增）
testcontainers[mysql]>=3.7.0
pymysql>=1.1.0
docker>=7.0.0
kubernetes>=28.1.0
```

---

**適用框架**：Python + Behave + SQLAlchemy + 任意基礎設施技術
