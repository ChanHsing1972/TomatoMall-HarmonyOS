import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { MessageItem } from '../model/Message';

export class MessageService {
  static async recent(): Promise<MessageItem[]> {
    const response = await httpClient.get<MessageItem[]>(`${ApiPaths.messages}/recent`, undefined, true);
    return response.data ?? [];
  }

  static async conversation(userId: number): Promise<MessageItem[]> {
    const response = await httpClient.get<MessageItem[]>(`${ApiPaths.messages}/conversation/${userId}`, undefined, true);
    return response.data ?? [];
  }

  static async sendMessage(receiverId: number, content: string): Promise<MessageItem> {
    const body = JSON.stringify({ receiverId, content });
    const response = await httpClient.post<MessageItem>(ApiPaths.messages, body, true);
    return ensureData(response.data, '发送消息失败');
  }

  static async markRead(messageId: number): Promise<string> {
    const response = await httpClient.post<string>(`${ApiPaths.messages}/${messageId}/read`, undefined, true);
    return ensureData(response.data, '标记已读失败');
  }

  static async clearChat(otherUserId: number): Promise<string> {
    const params: RequestParamPair[] = [{ key: 'otherUserId', value: `${otherUserId}` }];
    const response = await httpClient.delete<string>(ApiPaths.messages, true, params);
    return ensureData(response.data, '清空会话失败');
  }

  static async unreadCount(): Promise<number> {
    const response = await httpClient.get<number>(`${ApiPaths.messages}/unread/count`, undefined, true);
    return response.data ?? 0;
  }
}

function ensureData<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}
