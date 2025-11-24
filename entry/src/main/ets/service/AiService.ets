import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';

export class AiService {
  static async ask(question: string): Promise<string> {
    const response = await httpClient.post<string>(`${ApiPaths.ai}/answer`, JSON.stringify({ question }), true);
    if (response.data === undefined) {
      throw new Error('AI 回答获取失败');
    }
    return response.data;
  }
}
