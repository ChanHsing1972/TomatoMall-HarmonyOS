import http from '@ohos.net.http';
import { AppConfig } from '../config/AppConfig';
import { SessionManager } from '../storage/SessionManager';

export interface RequestParamPair {
  key: string;
  value: string;
}

export interface HttpRequestOptions {
  url: string;
  method?: http.RequestMethod;
  params?: RequestParamPair[];
  data?: string;
  needAuth?: boolean;
}

export interface ApiEnvelope<T> {
  code: string;
  msg?: string;
  data?: T;
}

interface HttpHeaderOptions {
  'Content-Type': string;
  token?: string;
}

interface ParsedEnvelope<T> {
  code?: string;
  msg?: string;
  data?: T;
}

export class HttpClient {
  async request<T>(options: HttpRequestOptions): Promise<ApiEnvelope<T>> {
    const client = http.createHttp();
    const targetUrl = this.composeUrl(options.url, options.params);
    const headers: HttpHeaderOptions = {
      'Content-Type': 'application/json'
    };
    if (options.needAuth) {
      const token = SessionManager.getToken();
      if (token.length > 0) {
        headers.token = token;
      }
    }
    try {
      const response = await client.request(targetUrl, {
        method: options.method ?? http.RequestMethod.GET,
        header: headers,
        extraData: options.data,
        readTimeout: AppConfig.requestTimeout,
        connectTimeout: AppConfig.requestTimeout
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error(`网络请求失败(${response.responseCode})`);
      }
      const normalized = this.normalizeBody(response.result);
      const payload = this.parseEnvelope<T>(normalized);
      if (payload.code !== '200') {
        throw new Error(payload.msg ?? '接口返回异常');
      }
      return payload;
    } finally {
      client.destroy();
    }
  }

  get<T>(url: string, params?: RequestParamPair[], needAuth?: boolean): Promise<ApiEnvelope<T>> {
    return this.request<T>({ url, params, needAuth, method: http.RequestMethod.GET });
  }

  post<T>(url: string, data?: string, needAuth?: boolean, params?: RequestParamPair[]): Promise<ApiEnvelope<T>> {
    return this.request<T>({ url, data, needAuth, params, method: http.RequestMethod.POST });
  }

  put<T>(url: string, data?: string, needAuth?: boolean, params?: RequestParamPair[]): Promise<ApiEnvelope<T>> {
    return this.request<T>({ url, data, needAuth, params, method: http.RequestMethod.PUT });
  }

  patch<T>(url: string, data?: string, needAuth?: boolean, params?: RequestParamPair[]): Promise<ApiEnvelope<T>> {
    // PATCH is not exposed in current http.RequestMethod enum, reuse PUT for partial updates.
    return this.request<T>({ url, data, needAuth, params, method: http.RequestMethod.PUT });
  }

  delete<T>(url: string, needAuth?: boolean, params?: RequestParamPair[]): Promise<ApiEnvelope<T>> {
    return this.request<T>({ url, needAuth, params, method: http.RequestMethod.DELETE });
  }

  private composeUrl(path: string, params?: RequestParamPair[]): string {
    const absolute = path.indexOf('http') === 0 ? path : `${AppConfig.baseUrl}${path}`;
    if (!params || params.length === 0) {
      return absolute;
    }
    const query: string[] = [];
    for (let i = 0; i < params.length; i++) {
      const pair = params[i];
      if (!pair.value || pair.value.length === 0) {
        continue;
      }
      query.push(`${encodeURIComponent(pair.key)}=${encodeURIComponent(pair.value)}`);
    }
    if (query.length === 0) {
      return absolute;
    }
    return `${absolute}?${query.join('&')}`;
  }

  private normalizeBody(result: string | number | boolean | object | null | undefined): string {
    if (typeof result === 'string') {
      return result;
    }
    if (result === undefined || result === null) {
      return '{}';
    }
    try {
      return JSON.stringify(result);
    } catch (error) {
      console.error('normalize body failed', error);
      return '{}';
    }
  }

  private parseEnvelope<T>(text: string): ApiEnvelope<T> {
    let parsed: ParsedEnvelope<T> | null = null;
    try {
      parsed = JSON.parse(text) as ParsedEnvelope<T> | null;
    } catch (error) {
      console.error('parse envelope failed', error);
      return { code: '', msg: '响应解析失败', data: undefined };
    }
    if (typeof parsed !== 'object' || parsed === null) {
      return { code: '', msg: '响应格式异常', data: undefined };
    }
    const envelope = parsed as ParsedEnvelope<T>;
    return {
      code: typeof envelope.code === 'string' ? envelope.code : '',
      msg: typeof envelope.msg === 'string' ? envelope.msg : undefined,
      data: envelope.data
    };
  }
}

export const httpClient = new HttpClient();
