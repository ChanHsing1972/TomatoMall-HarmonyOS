import { httpClient, RequestParamPair } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { MessageItem } from '../model/Message';

type BackendValue = string | number | boolean | null | undefined;

interface RawMessageItem {
  id?: BackendValue;
  senderId?: BackendValue;
  receiverId?: BackendValue;
  content?: BackendValue;
  isRead?: BackendValue;
  createTime?: BackendValue;
  senderName?: BackendValue;
  receiverName?: BackendValue;
  senderAvatar?: BackendValue;
  receiverAvatar?: BackendValue;
}

export class MessageService {
  static async recent(): Promise<MessageItem[]> {
    const response = await httpClient.get<RawMessageItem[]>(`${ApiPaths.messages}/recent`, undefined, true);
    return (response.data ?? []).map((item) => normalizeMessage(item));
  }

  static async conversation(userId: number): Promise<MessageItem[]> {
    const response = await httpClient.get<RawMessageItem[]>(`${ApiPaths.messages}/conversation/${userId}`, undefined, true);
    return (response.data ?? []).map((item) => normalizeMessage(item));
  }

  static async sendMessage(receiverId: number, content: string): Promise<MessageItem> {
    const params: RequestParamPair[] = [
      { key: 'receiverId', value: `${receiverId}` },
      { key: 'content', value: content }
    ];
    const response = await httpClient.post<RawMessageItem>(ApiPaths.messages, undefined, true, params);
    return normalizeMessage(ensureData(response.data, '发送消息失败'));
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

function normalizeMessage(source: RawMessageItem): MessageItem {
  return {
    id: toNumber(source.id),
    senderId: toNumber(source.senderId),
    receiverId: toNumber(source.receiverId),
    content: toStringValue(source.content),
    read: toBoolean(source.isRead),
    createdTime: toStringValue(source.createTime),
    senderName: toStringValue(source.senderName),
    receiverName: toStringValue(source.receiverName),
    senderAvatar: toStringValue(source.senderAvatar),
    receiverAvatar: toStringValue(source.receiverAvatar)
  };
}

function toStringValue(value: BackendValue): string | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value === 'string') {
    return value;
  }
  return `${value}`;
}

function toNumber(value: BackendValue): number | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value === 'number') {
    return value;
  }
  const num = Number(value);
  return isNaN(num) ? undefined : num;
}

function toBoolean(value: BackendValue): boolean | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value === 'boolean') {
    return value;
  }
  if (typeof value === 'string') {
    return value === 'true' || value === '1';
  }
  return Boolean(value);
}
