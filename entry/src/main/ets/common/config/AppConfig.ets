export interface AppConfigOptions {
  baseUrl: string;
  requestTimeout: number;
  pageSize: number;
}

export interface ApiPathConfig {
  accounts: string;
  login: string;
  products: string;
  cart: string;
  checkout: string;
  orders: string;
  ads: string;
  reader: string;
  comments: string;
  searchHistory: string;
  messages: string;
  productLike: string;
  ai: string;
  coupons: string;
}

export const AppConfig: AppConfigOptions = {
  /**
   * 后端服务基础地址，可根据真机/模拟器环境修改。
   * - 本机调试（模拟器访问宿主机）：http://10.0.2.2:8080
   * - 真机调试或已经部署到远端：改成对应的 IP/域名
   */
  baseUrl: 'http://10.0.2.2:8080',
  requestTimeout: 15000,
  pageSize: 20
};

export const ApiPaths: ApiPathConfig = {
  accounts: '/api/accounts',
  login: '/api/accounts/login',
  products: '/api/products',
  cart: '/api/cart',
  checkout: '/api/cart/checkout',
  orders: '/api/orders',
  ads: '/api/advertisements',
  reader: '/api/reader',
  comments: '/api/comments',
  searchHistory: '/api/search_history',
  messages: '/api/messages',
  productLike: '/api/productlike',
  ai: '/api/ai',
  coupons: '/api/coupons'
};
