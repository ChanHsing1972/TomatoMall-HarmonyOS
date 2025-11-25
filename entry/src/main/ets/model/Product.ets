export interface ProductSpec {
  id?: string;
  item?: string;
  value?: string;
  productId?: string;
}

export interface Product {
  id?: string;
  title?: string;
  author?: string;
  price?: string;
  rate?: number;
  description?: string;
  cover?: string;
  detail?: string;
  likeCount?: string;
  specifications?: ProductSpec[];
}
