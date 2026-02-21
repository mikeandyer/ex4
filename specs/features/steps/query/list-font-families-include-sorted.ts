import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢字型家族列表，include 為 [...ids]，排序為 {string}
 * @description 已認證用戶查詢字型家族列表，帶 include 與排序參數
 * @note include 參數為 JSON array（含內部引號），需使用 regex 匹配
 * @example
 *   When 用戶 "Dave" 查詢字型家族列表，include 為 ["FF-003", "FF-001"]，排序為 "include"
 */
When(/^用戶 "([^"]*)" 查詢字型家族列表，include 為 (\[.*?\])，排序為 "([^"]*)"$/, async function (this: CustomWorld, userName: string, includeJson: string, orderby: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const aliases: string[] = JSON.parse(includeJson);
  const realIds = aliases.map((alias) => this.ids.get(alias) ?? alias);
  const params = new URLSearchParams({ include: realIds.join(','), orderby });
  const response = await fetch(`${this.baseUrl}/api/font-families?${params}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
