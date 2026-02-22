import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step When 用戶 {string} 查詢剛建立的字型家族
 * @description 已認證用戶查詢最近一次建立操作回傳的字型家族（透過 queryResult 中的 id）
 * @example
 *   When 用戶 "Admin" 查詢剛建立的字型家族
 */
When('用戶 {string} 查詢剛建立的字型家族', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const data = this.queryResult as any;
  const id = data?.id;
  if (!id) throw new Error('沒有剛建立的字型家族 ID');
  const response = await fetch(`${this.baseUrl}/api/font-families/${id}`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });
  this.lastResponse = response;
});
