import { AppConfig } from '../config/AppConfig';

export function normalizeAssetUrl(url?: string): string | undefined {
  if (!url || url.length === 0) {
    return undefined;
  }
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url;
  }
  if (url.startsWith('//')) {
    return `https:${url}`;
  }
  if (url.startsWith('/')) {
    return `${trimTrailingSlash(AppConfig.baseUrl)}${url}`;
  }
  return `${trimTrailingSlash(AppConfig.baseUrl)}/${url}`;
}

function trimTrailingSlash(base: string): string {
  if (base.endsWith('/')) {
    return base.slice(0, -1);
  }
  return base;
}
