Feature: ValidateBlockForRendering

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Dave  | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- blockName 必須符合 namespace/block-name 格式

    Example: 不含斜線的 blockName 操作失敗
      When 系統驗證區塊可渲染性，blockName "latest-posts"
      Then 操作失敗
      And 錯誤訊息應為 "invalid block name"

    Example: namespace 為空的 blockName 操作失敗
      When 系統驗證區塊可渲染性，blockName "/latest-posts"
      Then 操作失敗
      And 錯誤訊息應為 "invalid block name"

    Example: block-name 為空的 blockName 操作失敗
      When 系統驗證區塊可渲染性，blockName "core/"
      Then 操作失敗
      And 錯誤訊息應為 "invalid block name"

  Rule: 前置（參數）- blockName 必須為系統中已註冊的區塊

    Example: 未註冊的區塊操作失敗
      When 系統驗證區塊可渲染性，blockName "custom/nonexistent-block"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（參數）- 區塊必須為動態區塊

    Example: 靜態區塊不可進行伺服器端渲染
      Given 系統中有已註冊靜態區塊 "core/paragraph"
      When 系統驗證區塊可渲染性，blockName "core/paragraph"
      Then 操作失敗
      And 錯誤訊息應為 "block is not dynamic"

  Rule: 前置（參數）- attributes 若提供須為合法的 JSON 物件

    Example: 合法的 attributes 驗證通過
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      When 系統驗證區塊可渲染性，blockName "core/latest-posts"，attributes postsToShow 5
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 已註冊的動態區塊驗證通過

    Example: core/latest-posts 驗證通過
      Given 系統中有已註冊動態區塊 "core/latest-posts"
      When 系統驗證區塊可渲染性，blockName "core/latest-posts"
      Then 操作成功

    Example: core/archives 驗證通過
      Given 系統中有已註冊動態區塊 "core/archives"
      When 系統驗證區塊可渲染性，blockName "core/archives"
      Then 操作成功
