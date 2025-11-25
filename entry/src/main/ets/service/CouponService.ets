import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { CouponItem } from '../model/Coupon';

type BackendValue = string | number | boolean | null | undefined;

interface RawCouponItem {
  id?: BackendValue;
  name?: BackendValue;
  description?: BackendValue;
  type?: BackendValue;
  value?: BackendValue;
  minimumSpend?: BackendValue;
  startDate?: BackendValue;
  endDate?: BackendValue;
  status?: BackendValue;
  receiveTime?: BackendValue;
  useTime?: BackendValue;
}

export class CouponService {
  static async listActive(): Promise<CouponItem[]> {
    const response = await httpClient.get<RawCouponItem[]>(ApiPaths.coupons);
    return (response.data ?? []).map((item) => CouponService.normalize(item));
  }

  static async listUser(status?: string): Promise<CouponItem[]> {
    const params: RequestParamPair[] | undefined = status ? [{ key: 'status', value: status }] : undefined;
    const response = await httpClient.get<RawCouponItem[]>(`${ApiPaths.coupons}/user`, params, true);
    return (response.data ?? []).map((item) => CouponService.normalize(item));
  }

  static async claim(couponId: number | string): Promise<string> {
    const normalized = typeof couponId === 'string' ? Number(couponId) : couponId;
    const response = await httpClient.post<string>(`${ApiPaths.coupons}/${normalized}/claim`, undefined, true);
    return ensureValue(response.data, '领取优惠券失败');
  }

  private static normalize(raw: RawCouponItem): CouponItem {
    return {
      id: CouponService.stringify(raw.id),
      name: CouponService.stringify(raw.name),
      description: CouponService.stringify(raw.description),
      type: CouponService.stringify(raw.type),
      value: CouponService.getNumber(raw.value),
      minimumSpend: CouponService.getNumber(raw.minimumSpend),
      startDate: CouponService.stringify(raw.startDate),
      endDate: CouponService.stringify(raw.endDate),
      status: CouponService.stringify(raw.status),
      receiveTime: CouponService.stringify(raw.receiveTime),
      useTime: CouponService.stringify(raw.useTime)
    };
  }

  private static stringify(value: string | number | boolean | null | undefined): string | undefined {
    if (value === undefined || value === null) {
      return undefined;
    }
    return `${value}`;
  }

  private static getNumber(value: string | number | boolean | null | undefined): number | undefined {
    if (value === undefined || value === null) {
      return undefined;
    }
    const num = typeof value === 'number' ? value : Number(value);
    return isNaN(num) ? undefined : num;
  }
}

function ensureValue<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}
