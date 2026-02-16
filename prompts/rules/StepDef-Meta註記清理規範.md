# Meta 註記清理規範

## 目的

移除開發過程中的臨時註記，保持程式碼乾淨。

---

## 刪除的內容

- `# TODO: [事件風暴部位: ...]`
- `# TODO: 參考 xxx-Handler.md 實作`
- `# [生成參考 Prompt: ...]`
- 其他開發過程中的臨時標記

---

## 保留的內容

- 必要的業務邏輯註解
- 必要的技術註解（如解釋複雜邏輯）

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

---

## 檢查清單

- [ ] 所有 `TODO: [事件風暴部位: ...]` 已刪除
- [ ] 所有 `TODO: 參考 xxx-Handler.md 實作` 已刪除
- [ ] 所有 `[生成參考 Prompt: ...]` 已刪除
- [ ] 必要的業務邏輯註解已保留
