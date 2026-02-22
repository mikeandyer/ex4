Feature: BuildStatusListResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view 或 edit

    Example: 無效的 context 值操作失敗
      When 系統組裝文章狀態列表回應，visibleStatuses ["publish", "draft"]，context "embed"
      Then 操作失敗

    Example: 無效的 context 值 invalid 操作失敗
      When 系統組裝文章狀態列表回應，visibleStatuses ["publish", "draft"]，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳格式應為以 slug 為 key 的 JSON 物件

    Example: 回傳以 slug 為 key 的物件格式
      When 系統組裝文章狀態列表回應，visibleStatuses ["publish", "draft"]，context "view"
      Then 操作成功
      And 查詢結果格式應為以 slug 為 key 的物件

  Rule: 後置（狀態）- view context 應回傳 name、slug、public、queryable、date_floating

    Example: view context 回傳 publish 狀態的基本屬性
      When 系統組裝文章狀態列表回應，visibleStatuses ["publish"]，context "view"
      Then 操作成功
      And 查詢結果 "publish" 的 name 應為 "Published"
      And 查詢結果 "publish" 的 public 應為 true
      And 查詢結果 "publish" 的 queryable 應為 true
      And 查詢結果 "publish" 的 date_floating 應為 false

    Example: view context 回傳 draft 狀態的基本屬性
      When 系統組裝文章狀態列表回應，visibleStatuses ["draft"]，context "view"
      Then 操作成功
      And 查詢結果 "draft" 的 name 應為 "Draft"
      And 查詢結果 "draft" 的 public 應為 false
      And 查詢結果 "draft" 的 queryable 應為 false
      And 查詢結果 "draft" 的 date_floating 應為 true

  Rule: 後置（狀態）- edit context 應回傳所有欄位含 private、protected、show_in_list

    Example: edit context 回傳含完整屬性的狀態資訊
      When 系統組裝文章狀態列表回應，visibleStatuses ["publish"]，context "edit"
      Then 操作成功
      And 查詢結果 "publish" 應包含 private 欄位
      And 查詢結果 "publish" 應包含 protected 欄位
      And 查詢結果 "publish" 應包含 show_in_list 欄位

  Rule: 後置（狀態）- 內建狀態屬性值應正確

    Example: pending 狀態屬性值
      When 系統組裝文章狀態列表回應，visibleStatuses ["pending"]，context "view"
      Then 操作成功
      And 查詢結果 "pending" 的 public 應為 false
      And 查詢結果 "pending" 的 queryable 應為 false
      And 查詢結果 "pending" 的 date_floating 應為 true

    Example: private 狀態屬性值
      When 系統組裝文章狀態列表回應，visibleStatuses ["private"]，context "view"
      Then 操作成功
      And 查詢結果 "private" 的 public 應為 false
      And 查詢結果 "private" 的 queryable 應為 false
      And 查詢結果 "private" 的 date_floating 應為 false

    Example: future 狀態屬性值
      When 系統組裝文章狀態列表回應，visibleStatuses ["future"]，context "view"
      Then 操作成功
      And 查詢結果 "future" 的 public 應為 false
      And 查詢結果 "future" 的 queryable 應為 false
      And 查詢結果 "future" 的 date_floating 應為 false

    Example: trash 狀態屬性值
      When 系統組裝文章狀態列表回應，visibleStatuses ["trash"]，context "view"
      Then 操作成功
      And 查詢結果 "trash" 的 public 應為 false
      And 查詢結果 "trash" 的 queryable 應為 false
      And 查詢結果 "trash" 的 date_floating 應為 false
