Feature: FilterStatusByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view 或 edit

    Example: 無效的 context 值操作失敗
      Given 系統中有文章狀態 "publish"，name "Published"，public true
      When 系統依 context 過濾文章狀態 "publish" 的回傳欄位，context "invalid"
      Then 操作失敗

    Example: embed context 不支援操作失敗
      Given 系統中有文章狀態 "publish"，name "Published"，public true
      When 系統依 context 過濾文章狀態 "publish" 的回傳欄位，context "embed"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳 name、slug、public、queryable、date_floating

    Example: view context 回傳 publish 的基本欄位
      Given 系統中有文章狀態 "publish"，name "Published"，public true，queryable true，date_floating false
      When 系統依 context 過濾文章狀態 "publish" 的回傳欄位，context "view"
      Then 操作成功
      And 查詢結果的 name 應為 "Published"
      And 查詢結果的 slug 應為 "publish"
      And 查詢結果的 public 應為 true
      And 查詢結果的 queryable 應為 true
      And 查詢結果的 date_floating 應為 false

  Rule: 後置（狀態）- view context 不應包含 private、protected、show_in_list

    Example: view context 不含 private 等欄位
      Given 系統中有文章狀態 "publish"，name "Published"，public true
      When 系統依 context 過濾文章狀態 "publish" 的回傳欄位，context "view"
      Then 操作成功
      And 查詢結果不應包含 private 欄位
      And 查詢結果不應包含 protected 欄位
      And 查詢結果不應包含 show_in_list 欄位

  Rule: 後置（狀態）- edit context 應回傳所有欄位

    Example: edit context 回傳含 private、protected、show_in_list 的完整欄位
      Given 系統中有文章狀態 "publish"，name "Published"，public true，queryable true，date_floating false
      When 系統依 context 過濾文章狀態 "publish" 的回傳欄位，context "edit"
      Then 操作成功
      And 查詢結果的 name 應為 "Published"
      And 查詢結果的 slug 應為 "publish"
      And 查詢結果應包含 private 欄位
      And 查詢結果應包含 protected 欄位
      And 查詢結果應包含 show_in_list 欄位
