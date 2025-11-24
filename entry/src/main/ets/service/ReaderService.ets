import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { ChapterItem } from '../model/Chapter';

export class ReaderService {
  static async chapters(productId: string): Promise<ChapterItem[]> {
    const params: RequestParamPair[] = [{ key: 'productId', value: productId }];
    const response = await httpClient.get<ChapterItem[]>(`${ApiPaths.reader}/list`, params);
    return response.data ?? [];
  }

  static async chapter(productId: string, chapterId: string): Promise<ChapterItem | undefined> {
    const params: RequestParamPair[] = [
      { key: 'productId', value: productId },
      { key: 'chapterId', value: chapterId }
    ];
    const response = await httpClient.get<ChapterItem>(ApiPaths.reader, params);
    return response.data;
  }
}
