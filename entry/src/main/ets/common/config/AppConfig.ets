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

export interface ServerEndpointConfig {
  emulator: string;
  remote: string;
}

export const AppServers: ServerEndpointConfig = {
  emulator: 'http://10.0.2.2:8080',
  remote: 'http://8.159.137.223:8080'
};

let runtimeBaseUrl: string | undefined;

export function setAppBaseUrl(url: string): void {
  runtimeBaseUrl = url;
}

function resolveBaseUrl(): string {
  if (runtimeBaseUrl !== undefined && runtimeBaseUrl.length > 0) {
    return runtimeBaseUrl;
  }
  return AppServers.remote;
}

export const AppConfig: AppConfigOptions = {
  /**
  * 后端服务基础地址，默认指向远端服务器。
  * - 若需本机联调，可调用 setAppBaseUrl，或直接改为 AppServers.emulator。
   */
  baseUrl: resolveBaseUrl(),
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
