import { User } from '../../model/User';
import { SEARCH_KEY } from './StorageKeys';

export const TOKEN_KEY = 'tomato_token';
export const USER_KEY = 'tomato_user';
export const CART_BADGE_KEY = 'tomato_cart_badge';
export const CART_SYNC_KEY = 'tomato_cart_sync_signal';

export class SessionManager {
  static initDefaults() {
    SessionManager.ensureValue(TOKEN_KEY, '');
    SessionManager.ensureValue(USER_KEY, '');
    SessionManager.ensureValue(CART_BADGE_KEY, 0);
    SessionManager.ensureValue(SEARCH_KEY, '');
    SessionManager.ensureValue(CART_SYNC_KEY, '');
  }

  static setToken(token?: string) {
    AppStorage.setOrCreate(TOKEN_KEY, token ?? '');
  }

  static getToken(): string {
    const token = AppStorage.get<string>(TOKEN_KEY);
    return token ?? '';
  }

  static hasLogin(): boolean {
    const token = AppStorage.get<string>(TOKEN_KEY);
    return token !== undefined && token.length > 0;
  }

  static setUser(user?: User) {
    if (!user) {
      AppStorage.setOrCreate(USER_KEY, '');
      return;
    }
    AppStorage.setOrCreate(USER_KEY, JSON.stringify(user));
  }

  static getUser(): User | undefined {
    const raw = AppStorage.get<string>(USER_KEY) ?? '';
    if (raw.length === 0) {
      return undefined;
    }
    try {
      return JSON.parse(raw) as User;
    } catch (_) {
      return undefined;
    }
  }

  static clear() {
    SessionManager.setToken('');
    SessionManager.setUser(undefined);
    SessionManager.setCartBadge(0);
  }

  static setCartBadge(count: number) {
    AppStorage.setOrCreate(CART_BADGE_KEY, count);
  }

  static getCartBadge(): number {
    return AppStorage.get<number>(CART_BADGE_KEY) ?? 0;
  }

  private static ensureValue(key: string, defaultValue: string | number) {
    if (!AppStorage.has(key)) {
      AppStorage.setOrCreate(key, defaultValue);
    }
  }

  static emitCartSync(): void {
    const token = `${Date.now()}_${Math.random()}`;
    AppStorage.setOrCreate(CART_SYNC_KEY, token);
  }
}
