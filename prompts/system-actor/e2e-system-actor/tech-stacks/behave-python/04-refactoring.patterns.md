# System-Refactoring Patterns (behave-python)

## Framework
Python + Behave + SQLAlchemy + Testcontainers

## Test Commands

```bash
# Confirm green before refactoring
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore

# After each refactoring step
behave ${ALL_FEATURES_DIR}/ --tags=~@ignore
```

## Refactoring rules reference
See `prompts/rules/tech-stacks/fastapi-python/` for Python-specific coding standards.

---

**適用框架**：Python + Behave + SQLAlchemy + Testcontainers
