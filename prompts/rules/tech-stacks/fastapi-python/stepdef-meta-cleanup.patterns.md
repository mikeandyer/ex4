# Meta 註記清理規範 — Python Behave Code Patterns

> 對應核心規範：`../../StepDef-Meta註記清理規範.core.md`

---

## 範例

**重構前：**
```python
@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    """
    TODO: [事件風暴部位: Aggregate - LessonProgress]
    TODO: 參考 Aggregate-Given-Handler.md 實作
    """
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    # 狀態映射
    status_mapping = {...}
    db_status = status_mapping.get(status, status)

    progress_entity = LessonProgress(...)
    repository.save(progress_entity)
    context.ids[user_name] = progress_entity.user_id
```

**重構後：**
```python
@given('用戶 "{user_name}" 在課程 {lesson_id:d} 的進度為 {progress:d}%，狀態為 "{status}"')
def step_impl(context, user_name, lesson_id, progress, status):
    db_session = context.db_session
    repository = LessonProgressRepository(db_session)

    # 狀態映射（中文 → 英文 enum）
    status_mapping = {...}
    db_status = status_mapping.get(status, status)

    progress_entity = LessonProgress(...)
    repository.save(progress_entity)
    context.ids[user_name] = progress_entity.user_id
```
