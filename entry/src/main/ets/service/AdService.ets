import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { Advertisement } from '../model/Ad';
import { normalizeAssetUrl } from '../common/utils/Url';

export class AdService {
  static async list(): Promise<Advertisement[]> {
    const response = await httpClient.get<Advertisement[]>(ApiPaths.ads);
    return AdService.mapAds(response.data);
  }

  private static mapAds(items?: Advertisement[]): Advertisement[] {
    if (!items) {
      return [];
    }
    return items.map((ad) => AdService.withNormalizedImage(ad));
  }

  private static withNormalizedImage(source: Advertisement): Advertisement {
    const cloned: Advertisement = {
      id: source.id,
      title: source.title,
      content: source.content,
      imgUrl: normalizeAssetUrl(source.imgUrl),
      productId: source.productId
    };
    return cloned;
  }
}
