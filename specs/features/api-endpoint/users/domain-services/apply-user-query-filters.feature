Feature: ApplyUserQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
    And 系統中有以下可見用戶集合：
      | key     | username  | slug      | role       | has_published_posts |
      | USR-001 | author1   | author1   | AUTHOR     | true                |
      | USR-002 | editor1   | editor1   | EDITOR     | true                |
      | USR-003 | sub1      | sub1      | SUBSCRIBER | false               |
      | USR-004 | author2   | author2   | AUTHOR     | false               |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 各篩選參數為可選

    Example: 不提供任何篩選時回傳所有可見用戶
      When 系統對用戶集合套用查詢篩選
      Then 操作成功
      And 查詢結果應包含 4 筆用戶

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 roles 時結果應僅包含具有指定角色的用戶

    Example: 篩選 AUTHOR 角色
      When 系統對用戶集合套用查詢篩選，roles ["AUTHOR"]
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果應包含用戶 "USR-004"
      And 查詢結果不應包含用戶 "USR-002"

  Rule: 後置（狀態）- 指定 slug 時結果應僅包含指定 slug 的用戶

    Example: 篩選特定 slug
      When 系統對用戶集合套用查詢篩選，slug "editor1"
      Then 操作成功
      And 查詢結果應包含用戶 "USR-002"
      And 查詢結果不應包含用戶 "USR-001"

  Rule: 後置（狀態）- 指定 include 時結果應僅包含指定 ID 的用戶

    Example: 篩選特定 ID 集合
      When 系統對用戶集合套用查詢篩選，include ["USR-001", "USR-003"]
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果應包含用戶 "USR-003"
      And 查詢結果不應包含用戶 "USR-002"

  Rule: 後置（狀態）- 指定 exclude 時結果應排除指定 ID 的用戶

    Example: 排除特定 ID
      When 系統對用戶集合套用查詢篩選，exclude ["USR-003"]
      Then 操作成功
      And 查詢結果不應包含用戶 "USR-003"
      And 查詢結果應包含用戶 "USR-001"

  Rule: 後置（狀態）- 指定 search 時應對 username、display_name、slug 進行搜尋

    Example: 搜尋符合 username 的用戶
      When 系統對用戶集合套用查詢篩選，search "author"
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果應包含用戶 "USR-004"

  Rule: 後置（狀態）- 指定 has_published_posts 為 true 時結果應僅包含有已發布文章的用戶

    Example: 篩選有已發布文章的用戶
      When 系統對用戶集合套用查詢篩選，has_published_posts true
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果應包含用戶 "USR-002"
      And 查詢結果不應包含用戶 "USR-003"
      And 查詢結果不應包含用戶 "USR-004"
