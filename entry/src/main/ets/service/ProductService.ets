import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { Product } from '../model/Product';

export class ProductService {
  static async list(): Promise<Product[]> {
    const response = await httpClient.get<Product[]>(ApiPaths.products);
    return response.data ?? [];
  }

  static async detail(id: string): Promise<Product | undefined> {
    const response = await httpClient.get<Product>(`${ApiPaths.products}/${id}`);
    return response.data;
  }

  static async search(keyword: string): Promise<Product[]> {
    const params: RequestParamPair[] = [{ key: 'keyword', value: keyword }];
    const response = await httpClient.get<Product[]>(`${ApiPaths.products}/search`, params);
    return response.data ?? [];
  }
}
