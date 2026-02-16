# SOLID 設計原則

## 目的

確保程式碼好讀、好維護、好擴充。重構時必須遵守這些原則。

---

## S - Single Responsibility Principle（單一職責原則）

每個類別/函式只負責一件事。

**範例：**
```python
# ❌ Service 做太多事
class AssignmentService:
    def submit_assignment(self, user_id, content):
        # 驗證權限
        if not self._check_permission(user_id):
            raise PermissionError()
        # 驗證內容
        if len(content) < 10:
            raise ValueError()
        # 儲存資料
        self.repository.save(...)
        # 發送通知
        self._send_email(user_id)

# ✅ 職責分離
class AssignmentService:
    def __init__(self, assignment_repo, permission_validator, notification_service):
        self.assignment_repo = assignment_repo
        self.permission_validator = permission_validator
        self.notification_service = notification_service

    def submit_assignment(self, user_id, content):
        self.permission_validator.validate(user_id)  # 權限驗證交給專門的類別
        assignment = Assignment(user_id=user_id, content=content)
        self.assignment_repo.save(assignment)
        self.notification_service.notify(user_id)  # 通知交給專門的服務
```

---

## O - Open/Closed Principle（開放封閉原則）

對擴展開放，對修改封閉。新增功能時應透過擴展而非修改現有程式碼。

---

## L - Liskov Substitution Principle（里氏替換原則）

子類別應該可以替換父類別而不影響程式正確性。

---

## I - Interface Segregation Principle（介面隔離原則）

不應強迫客戶端依賴它不需要的介面。

---

## D - Dependency Inversion Principle（依賴反轉原則）

高層模組不應依賴低層模組，兩者都應依賴抽象。

**範例：**
```python
# ✅ Service 透過建構子注入 Repository
class LessonProgressService:
    def __init__(self, lesson_progress_repo, journey_subscription_repo):
        self.lesson_progress_repo = lesson_progress_repo
        self.journey_subscription_repo = journey_subscription_repo

    def update_progress(self, user_id, lesson_id, progress):
        # 業務邏輯使用注入的 repository
        subscription = self.journey_subscription_repo.find_by_user(user_id)
        if not subscription:
            raise SubscriptionNotFoundError()
        # ...
```

---

## 檢查清單

- [ ] 每個類別/函式只負責一件事
- [ ] Service 透過建構子注入 Repository
- [ ] 高層模組不直接依賴低層模組
