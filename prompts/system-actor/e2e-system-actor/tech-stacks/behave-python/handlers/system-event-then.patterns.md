# Event-Then-Handler Patterns (Python Behave)

## Pattern Examples (Python Behave)

### Pattern 1: 驗證事件觸發（DataTable）

```gherkin
And 應觸發 DeploymentCompleted 事件：
  | field                 | value       |
  | websiteId             | WEB-001     |
  | wordpressUrl          | (已設定)    |
  | wpAdminUrl            | (已設定)    |
  | wpAdminUser           | (已設定)    |
  | wpAdminPassword       | (已設定)    |
  | deploymentCompletedAt | (已設定)    |
```

```python
from behave import then


@then('應觸發 {event_type} 事件：')
def step_impl(context, event_type):
    # 篩選指定類型的事件
    events = [e for e in context.domain_events if e.type == event_type]

    assert len(events) >= 1, \
        f"預期至少 1 個 {event_type} 事件，但找到 {len(events)} 個。" \
        f"已收集的事件：{[e.type for e in context.domain_events]}"

    event = events[-1]  # 取最近一個

    # 逐欄位驗證
    for row in context.table:
        field = row['field']
        expected_value = row['value']

        actual_value = getattr(event, field, None)

        if expected_value == '(已設定)':
            # 存在性檢查
            assert actual_value is not None, \
                f"事件 {event_type} 的欄位 {field} 預期已設定，但為 None"
        else:
            # 精確值匹配
            assert str(actual_value) == expected_value, \
                f"事件 {event_type} 的欄位 {field} 預期 {expected_value}，實際 {actual_value}"
```

### Pattern 2: 驗證事件未觸發

```gherkin
And 不應觸發任何事件
```

```python
from behave import then


@then('不應觸發任何事件')
def step_impl(context):
    assert len(context.domain_events) == 0, \
        f"預期無事件，但收到 {len(context.domain_events)} 個事件：" \
        f"{[e.type for e in context.domain_events]}"
```

---

## EventCollector Interface

```python
# app/ports/event_collector.py

from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import Any


@dataclass
class DomainEvent:
    """領域事件基底類別"""
    type: str  # 事件類型名稱

    def __getattr__(self, name: str) -> Any:
        """允許動態存取欄位"""
        raise AttributeError(f"事件 {self.type} 沒有欄位 {name}")


class EventCollector(ABC):
    @abstractmethod
    def emit(self, event: DomainEvent) -> None:
        """發送領域事件"""
        pass

    @abstractmethod
    def get_events(self) -> list[DomainEvent]:
        """取得所有已收集的事件"""
        pass

    @abstractmethod
    def clear(self) -> None:
        """清空事件"""
        pass
```

---

## InMemoryEventCollector（測試用）

```python
# ${HELPERS_DIR}/in_memory_event_collector.py

from app.ports.event_collector import DomainEvent, EventCollector


class InMemoryEventCollector(EventCollector):
    """記憶體中的事件收集器（測試用）"""

    def __init__(self):
        self._events: list[DomainEvent] = []

    def emit(self, event: DomainEvent) -> None:
        self._events.append(event)

    def get_events(self) -> list[DomainEvent]:
        return list(self._events)

    def clear(self) -> None:
        self._events.clear()
```

---

## DomainEvent dataclass with `__getattr__`

```python
from dataclasses import dataclass, field
from typing import Any


@dataclass
class DomainEvent:
    type: str
    _fields: dict[str, Any] = field(default_factory=dict, repr=False)

    def __init__(self, type: str, **kwargs):
        self.type = type
        self._fields = kwargs

    def __getattr__(self, name: str) -> Any:
        if name.startswith('_'):
            raise AttributeError(name)
        try:
            return self._fields[name]
        except KeyError:
            raise AttributeError(f"事件 {self.type} 沒有欄位 {name}")
```

這樣 Feature File 中的欄位名稱（camelCase）可以直接對應到事件的動態欄位：

```python
event = DomainEvent(
    type="DeploymentCompleted",
    websiteId="WEB-001",
    wordpressUrl="https://...",
)

# 直接存取
event.websiteId  # "WEB-001"
event.wordpressUrl  # "https://..."
```

---

## Domain Service 使用 EventCollector

```python
# ${SRC_DIR}/services/configure_dns_service.py

from app.ports.event_collector import DomainEvent


class ConfigureDNSService:
    def __init__(self, ..., event_collector: EventCollector):
        self.event_collector = event_collector

    def execute(self, website_id: str) -> None:
        # ... 執行 DNS 設定 ...

        # 發送事件
        self.event_collector.emit(DomainEvent(
            type="DeploymentCompleted",
            websiteId=website_id,
            wordpressUrl=wordpress_url,
            wpAdminUrl=wp_admin_url,
            wpAdminUser=wp_admin_user,
            wpAdminPassword=wp_admin_password,
            deploymentCompletedAt=completed_at,
        ))
```

---

## environment.py Integration

```python
# ${FEATURE_DIR}/environment.py

from helpers.in_memory_event_collector import InMemoryEventCollector

def before_scenario(context, scenario):
    # 初始化事件收集器
    context.event_collector = InMemoryEventCollector()
    context.domain_events = context.event_collector.get_events()

    # 注入到 Services ...

def after_scenario(context, scenario):
    # 清空事件
    context.event_collector.clear()
```

**注意**：由於 `context.domain_events` 是 list 的引用，Service emit 的事件會自動出現在 `context.domain_events` 中，不需要額外同步。

---

## Critical Rules Code Examples

### R1: 事件透過 EventCollector 收集

```python
# ✅ 正確：從 context.domain_events 取得
events = [e for e in context.domain_events if e.type == "DeploymentCompleted"]

# ❌ 錯誤：從資料庫查詢
events = event_repo.find_by_type("DeploymentCompleted")
```

### R2: 依事件類型篩選

```python
# ✅ 正確：依類型篩選
events = [e for e in context.domain_events if e.type == event_type]
```

### R3: `(已設定)` 表示 NOT NULL

```python
if expected_value == '(已設定)':
    assert actual_value is not None
```

### R4: 精確值使用字串比較

```python
assert str(actual_value) == expected_value
```

### R5: Assert 訊息包含事件資訊

```python
# ✅ 正確：清晰的訊息
assert len(events) >= 1, \
    f"預期 {event_type} 事件，但找到 {len(events)} 個。" \
    f"已收集：{[e.type for e in context.domain_events]}"
```

---

## File Organization

```
${STEP_DEFINITIONS_DIR}/
└── event_then/
    └── deployment_completed.py    # @then('應觸發 DeploymentCompleted 事件：')

${HELPERS_DIR}/
└── in_memory_event_collector.py   # InMemoryEventCollector

# 放置位置見 ${ARCHITECTURE_PATH}
app/ports/
└── event_collector.py             # EventCollector Interface + DomainEvent
```

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
