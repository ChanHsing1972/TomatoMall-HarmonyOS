import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { CouponItem } from '../model/Coupon';

export class CouponService {
  static async listActive(): Promise<CouponItem[]> {
    const response = await httpClient.get<CouponItem[]>(ApiPaths.coupons);
    return response.data ?? [];
  }

  static async listUser(status?: string): Promise<CouponItem[]> {
    const params: RequestParamPair[] | undefined = status ? [{ key: 'status', value: status }] : undefined;
    const response = await httpClient.get<CouponItem[]>(`${ApiPaths.coupons}/user`, params, true);
    return response.data ?? [];
  }

  static async claim(couponId: number): Promise<string> {
    const response = await httpClient.post<string>(`${ApiPaths.coupons}/${couponId}/claim`, undefined, true);
    return ensureValue(response.data, '领取优惠券失败');
  }
}

function ensureValue<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}
