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

export interface OrderItem {
  id?: number;
  orderNo?: string;
  totalAmount?: string | number;
  payAmount?: string | number;
  status?: string;
  createdTime?: string;
  paymentMethod?: string;
  shippingAddress?: ShippingAddress;
}
