import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { CartItem, CartList } from '../model/Cart';
import { OrderPayload } from '../model/Order';

export class CartService {
  static async fetchList(): Promise<CartList> {
    const response = await httpClient.get<CartList>(ApiPaths.cart, undefined, true);
    const data = response.data;
    if (!data) {
      return { items: [], total: 0, totalAmount: 0 };
    }
    return {
      items: data.items ?? [],
      total: data.total,
      totalAmount: data.totalAmount
    };
  }

  static async add(item: CartItem): Promise<CartItem> {
    const response = await httpClient.post<CartItem>(ApiPaths.cart, JSON.stringify(item), true);
    return CartService.ensureData(response.data, '添加购物袋失败');
  }

  static async remove(cartItemId: string): Promise<boolean> {
    const response = await httpClient.delete<boolean>(`${ApiPaths.cart}/${cartItemId}`, true);
    return CartService.ensureData(response.data, '删除购物袋失败');
  }

  static async update(cartItemId: string, quantity: number): Promise<boolean> {
    const response = await httpClient.patch<boolean>(`${ApiPaths.cart}/${cartItemId}`, JSON.stringify({ quantity }), true);
    return CartService.ensureData(response.data, '更新数量失败');
  }

  static async checkout(payload: OrderPayload): Promise<string> {
    const response = await httpClient.post<string>(ApiPaths.checkout, JSON.stringify(payload), true);
    return CartService.ensureData(response.data, '结算失败');
  }

  private static ensureData<T>(value: T | undefined, message: string): T {
    if (value === undefined) {
      throw new Error(message);
    }
    return value;
  }
}
