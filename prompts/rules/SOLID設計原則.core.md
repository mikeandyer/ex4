# SOLID 設計原則

## 目的

確保程式碼好讀、好維護、好擴充。重構時必須遵守這些原則。

---

## S - Single Responsibility Principle（單一職責原則）

每個類別/函式只負責一件事。

- 一個類別只做一個功能領域的事
- 若一個類別同時處理驗證、儲存、通知，應拆成各自負責的類別
- 職責分離讓每個類別更容易被獨立測試和替換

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

- Service 不直接實例化 Repository，而是透過建構子注入
- 讓測試環境和生產環境可以使用不同的實作

---

## 檢查清單

- [ ] 每個類別/函式只負責一件事
- [ ] Service 透過建構子注入 Repository
- [ ] 高層模組不直接依賴低層模組

---

> **Code Patterns**:
> - `tech-stacks/fastapi-python/SOLID.patterns.md` — Python FastAPI 實作範例
> - `tech-stacks/nextjs-typescript/SOLID.patterns.md` — Next.js TypeScript 實作範例
> - `tech-stacks/react-typescript/SOLID.patterns.md` — React TypeScript 實作範例
