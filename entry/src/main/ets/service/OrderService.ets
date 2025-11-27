import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { OrderItem, ShippingAddress, OrderProductItem } from '../model/Order';

type BackendValue = string | number | boolean | null | undefined;

interface RawShippingAddress {
  name?: BackendValue;
  telephone?: BackendValue;
  postalCode?: BackendValue;
  address?: BackendValue;
}

interface RawOrderProduct {
  productId?: BackendValue;
  title?: BackendValue;
  cover?: BackendValue;
  price?: BackendValue;
  quantity?: BackendValue;
}

interface RawOrderItem {
  orderId?: BackendValue;
  totalAmount?: BackendValue;
  payAmount?: BackendValue;
  discountAmount?: BackendValue;
  userCouponId?: BackendValue;
  status?: BackendValue;
  createTime?: BackendValue;
  paymentMethod?: BackendValue;
  shippingAddress?: RawShippingAddress;
  name?: BackendValue;
  telephone?: BackendValue;
  postalCode?: BackendValue;
  address?: BackendValue;
  items?: RawOrderProduct[];
  orderItems?: RawOrderProduct[];
}

export interface PaymentIntent {
  paymentForm?: string;
  paymentUrl?: string;
  totalAmount?: string | number;
  paymentMethod?: string;
  orderId?: string | number;
}

export class OrderService {
  static async list(): Promise<OrderItem[]> {
    const response = await httpClient.get<RawOrderItem[]>(ApiPaths.orders, undefined, true);
    return (response.data ?? []).map((item) => normalizeOrder(item));
  }

  static async detail(orderId: string): Promise<OrderItem> {
    const response = await httpClient.get<RawOrderItem>(`${ApiPaths.orders}/${orderId}`, undefined, true);
    return normalizeOrder(ensureValue(response.data, '获取订单详情失败'));
  }

  static async delete(orderId: string): Promise<boolean> {
    const response = await httpClient.delete<boolean>(`${ApiPaths.orders}/${orderId}`, true);
    return ensureValue(response.data, '删除订单失败');
  }

  static async pay(orderId: string): Promise<PaymentIntent> {
    const response = await httpClient.post<PaymentIntent>(`${ApiPaths.orders}/${orderId}/pay`, undefined, true);
    return ensureValue(response.data, '发起支付失败');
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

export function resolvePaymentUrl(intent?: PaymentIntent): string {
  if (!intent) {
    return '';
  }
  if (intent.paymentUrl && intent.paymentUrl.length > 0) {
    return intent.paymentUrl;
  }
  if (typeof intent.paymentForm === 'string' && intent.paymentForm.length > 0) {
    return intent.paymentForm;
  }
  return '';
}

function ensureValue<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}

function normalizeOrder(source: RawOrderItem): OrderItem {
  return {
    id: toNumber(source.orderId),
    orderNo: toStringValue(source.orderId),
    totalAmount:
      toNumber(source.payAmount ?? source.totalAmount) ?? toNumber(source.totalAmount) ?? toStringValue(source.totalAmount),
    payAmount: toNumber(source.payAmount) ?? toStringValue(source.payAmount),
    discountAmount: toNumber(source.discountAmount) ?? toStringValue(source.discountAmount),
    userCouponId: toStringValue(source.userCouponId),
    status: toStringValue(source.status),
    createdTime: toStringValue(source.createTime),
    paymentMethod: toStringValue(source.paymentMethod),
    shippingAddress: deriveShippingAddress(source),
    items: (source.orderItems ?? source.items ?? []).map(normalizeOrderItem)
  };
}

function normalizeOrderItem(source: RawOrderProduct): OrderProductItem {
  return {
    productId: toStringValue(source.productId),
    title: toStringValue(source.title),
    cover: toStringValue(source.cover),
    price: toNumber(source.price) ?? toStringValue(source.price),
    quantity: toNumber(source.quantity)
  };
}

function deriveShippingAddress(source: RawOrderItem): ShippingAddress | undefined {
  if (source.shippingAddress) {
    return {
      name: toStringValue(source.shippingAddress.name),
      telephone: toStringValue(source.shippingAddress.telephone),
      postalCode: toStringValue(source.shippingAddress.postalCode),
      address: toStringValue(source.shippingAddress.address)
    };
  }
  if (source.name || source.telephone || source.postalCode || source.address) {
    return {
      name: toStringValue(source.name),
      telephone: toStringValue(source.telephone),
      postalCode: toStringValue(source.postalCode),
      address: toStringValue(source.address)
    };
  }
  return undefined;
}

function toStringValue(value: BackendValue): string | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value === 'string') {
    return value;
  }
  return `${value}`;
}

function toNumber(value: BackendValue): number | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value === 'number') {
    return value;
  }
  const num = Number(value);
  return isNaN(num) ? undefined : num;
}
