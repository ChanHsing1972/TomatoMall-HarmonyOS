export interface CouponItem {
  id?: string;
  name?: string;
  description?: string;
  type?: string;
  value?: string | number;
  minimumSpend?: string | number;
  startDate?: string;
  endDate?: string;
  status?: string;
  receiveTime?: string;
  useTime?: string;
}
