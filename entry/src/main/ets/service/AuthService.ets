import { httpClient } from '../common/network/HttpClient';
import { ApiPaths } from '../common/config/AppConfig';
import { User } from '../model/User';
import { SessionManager } from '../common/storage/SessionManager';

export class AuthService {
  static async login(username: string, password: string): Promise<User | undefined> {
    const body = JSON.stringify({ username, password });
    const response = await httpClient.post<string>(ApiPaths.login, body);
    const token = ensureValue(response.data, '登录失败');
    SessionManager.setToken(token);
    const info = await AuthService.fetchProfile(username);
    SessionManager.setUser(info);
    return info;
  }

  static async register(payload: User): Promise<string> {
    const normalizedRole = payload.role ? payload.role.toLowerCase() : 'user';
    const requestBody: User = {
      id: payload.id,
      username: payload.username,
      name: payload.name,
      avatar: payload.avatar,
      telephone: payload.telephone,
      password: payload.password,
      location: payload.location,
      role: normalizedRole,
      email: payload.email,
      createTime: payload.createTime
    };
    const response = await httpClient.post<string>(ApiPaths.accounts, JSON.stringify(requestBody));
    return ensureValue(response.data, '注册失败');
  }

  static async fetchProfile(username: string): Promise<User | undefined> {
    const response = await httpClient.get<User>(`${ApiPaths.accounts}/${username}`, undefined, true);
    return response.data;
  }

  static async updateProfile(payload: Partial<User>): Promise<string> {
    const response = await httpClient.put<string>(ApiPaths.accounts, JSON.stringify(payload), true);
    return ensureValue(response.data, '更新资料失败');
  }

  static async getAllUsers(): Promise<User[]> {
    const response = await httpClient.get<User[]>(ApiPaths.accounts, undefined, true);
    return response.data ?? [];
  }
}

function ensureValue<T>(value: T | undefined, message: string): T {
  if (value === undefined) {
    throw new Error(message);
  }
  return value;
}
