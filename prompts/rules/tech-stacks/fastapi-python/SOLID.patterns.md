# SOLID 設計原則 — Python Code Patterns

> 對應核心規範：`../../SOLID設計原則.core.md`

---

## S - Single Responsibility Principle（單一職責原則）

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

## D - Dependency Inversion Principle（依賴反轉原則）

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
