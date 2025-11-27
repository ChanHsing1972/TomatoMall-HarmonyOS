export interface ShippingAddress {
  name?: string;
  telephone?: string;
  postalCode?: string;
  address?: string;
}

export interface OrderPayload {
  cartItemIds: string[];
  shippingAddress: ShippingAddress;
  paymentMethod: string;
}

export interface OrderProductItem {
  productId?: string;
  title?: string;
  cover?: string;
  price?: string | number;
  quantity?: number;
}

export interface OrderItem {
  id?: number;
  orderNo?: string;
  totalAmount?: string | number;
  payAmount?: string | number;
  discountAmount?: string | number;
  userCouponId?: string;
  status?: string;
  createdTime?: string;
  paymentMethod?: string;
  shippingAddress?: ShippingAddress;
  items?: OrderProductItem[];
}
