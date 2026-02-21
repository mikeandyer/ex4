# 程式碼品質規範 — Python Code Patterns

> 對應核心規範：`../../程式碼品質規範.core.md`

---

## Early Return 原則

```python
# ❌ 深層巢狀
def process(data):
    if data:
        if data.is_valid():
            if data.has_permission():
                return process_data(data)
            else:
                raise PermissionError()
        else:
            raise ValueError()
    else:
        raise DataError()

# ✅ Early return
def process(data):
    if not data:
        raise DataError()
    if not data.is_valid():
        raise ValueError()
    if not data.has_permission():
        raise PermissionError()

    return process_data(data)
```

---

## 靜態屬性優化

```python
# ❌ 每次調用都創建
class Service:
    def process(self, status):
        mapping = {"A": "狀態A", "B": "狀態B"}  # 每次都創建
        return mapping.get(status)

# ✅ 類別靜態屬性
class Service:
    STATUS_MAPPING = {"A": "狀態A", "B": "狀態B"}  # 只創建一次

    def process(self, status):
        return self.STATUS_MAPPING.get(status)
```

---

## 命名清晰化

```python
# ❌ 不清楚的命名
def process(data):
    result = data.get("id")
    return result

# ✅ 清晰的命名
def extract_user_id_from_context(context_data):
    user_id = context_data.get("user_id")
    return user_id
```

---

## DRY 原則（Don't Repeat Yourself）

```python
# ❌ 重複的驗證邏輯
def update_progress(...):
    subscription = self.repo.find_by_user(user_id)
    if not subscription:
        raise SubscriptionNotFoundError()
    # ...

def submit_assignment(...):
    subscription = self.repo.find_by_user(user_id)
    if not subscription:
        raise SubscriptionNotFoundError()
    # ...

# ✅ 提取共用方法
def _validate_subscription(self, user_id):
    subscription = self.journey_subscription_repo.find_by_user(user_id)
    if not subscription:
        raise SubscriptionNotFoundError()
    return subscription

def update_progress(self, user_id, ...):
    subscription = self._validate_subscription(user_id)
    # ...

def submit_assignment(self, user_id, ...):
    subscription = self._validate_subscription(user_id)
    # ...
```
