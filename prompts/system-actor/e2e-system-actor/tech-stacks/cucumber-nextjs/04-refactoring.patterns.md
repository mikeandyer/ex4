# System-Refactoring Patterns (cucumber-nextjs)

## Framework
TypeScript + cucumber-js + Prisma + Next.js (App Router)

## Test Commands

```bash
# Confirm green before refactoring
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"

# After each refactoring step
npx cucumber-js ${ALL_FEATURES_DIR}/ --tags "not @ignore"
```

## Refactoring rules reference
See `prompts/rules/tech-stacks/` for TypeScript-specific coding standards (if available).

---

**適用框架**：TypeScript + cucumber-js + Prisma + Next.js (App Router)
