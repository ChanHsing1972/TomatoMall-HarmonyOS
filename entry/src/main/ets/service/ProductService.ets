import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { Product } from '../model/Product';
import { normalizeAssetUrl } from '../common/utils/Url';

export class ProductService {
  static async list(): Promise<Product[]> {
    const response = await httpClient.get<Product[]>(ApiPaths.products);
    return ProductService.mapProducts(response.data);
  }

  static async detail(id: string): Promise<Product | undefined> {
    const response = await httpClient.get<Product>(`${ApiPaths.products}/${id}`);
    return ProductService.withCoverOptional(response.data);
  }

  static async search(keyword: string): Promise<Product[]> {
    const params: RequestParamPair[] = [{ key: 'keyword', value: keyword }];
    const response = await httpClient.get<Product[]>(`${ApiPaths.products}/search`, params);
    return ProductService.mapProducts(response.data);
  }

  private static mapProducts(list?: Product[]): Product[] {
    if (!list) {
      return [];
    }
    return list.map((item) => ProductService.withCover(item));
  }

  private static withCover(item: Product): Product {
    const cloned: Product = {
      id: item.id,
      title: item.title,
      price: item.price,
      rate: item.rate,
      description: item.description,
      cover: normalizeAssetUrl(item.cover),
      detail: item.detail,
      likeCount: item.likeCount,
      specifications: item.specifications
    };
    return cloned;
  }

  private static withCoverOptional(item?: Product): Product | undefined {
    if (!item) {
      return undefined;
    }
    return ProductService.withCover(item);
  }
}
