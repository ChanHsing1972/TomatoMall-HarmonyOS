export interface CartItem {
  cartItemId?: string;
  productId?: string;
  title?: string;
  price?: string;
  description?: string;
  cover?: string;
  detail?: string;
  quantity: number;
}

export interface CartList {
  items: CartItem[];
  total?: number;
  totalAmount?: string | number;
}
