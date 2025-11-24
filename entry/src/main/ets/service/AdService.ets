import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { Advertisement } from '../model/Ad';

export class AdService {
  static async list(): Promise<Advertisement[]> {
    const response = await httpClient.get<Advertisement[]>(ApiPaths.ads);
    return response.data ?? [];
  }
}
