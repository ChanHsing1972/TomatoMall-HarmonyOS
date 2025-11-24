import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { OrderItem } from '../model/Order';

export class OrderService {
  static async list(): Promise<OrderItem[]> {
    const response = await httpClient.get<OrderItem[]>(ApiPaths.orders, undefined, true);
    return response.data ?? [];
  }

  static async delete(orderId: string): Promise<boolean> {
    const response = await httpClient.delete<boolean>(`${ApiPaths.orders}/${orderId}`, true);
    return ensureValue(response.data, '删除订单失败');
  }

  static async applyCoupon(orderId: number, couponId: number): Promise<string> {
    const response = await httpClient.post<string>(`${ApiPaths.orders}/${orderId}/coupons/${couponId}`, undefined, true);
    return ensureValue(response.data, '使用优惠券失败');
  }

  static async removeCoupon(orderId: number): Promise<boolean> {
    const response = await httpClient.delete<boolean>(`${ApiPaths.orders}/${orderId}/coupons`, true);
    return ensureValue(response.data, '移除优惠券失败');
  }
}

function ensureValue<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}
