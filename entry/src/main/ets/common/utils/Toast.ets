import { promptAction } from '@kit.ArkUI';

export function showToast(message: string) {
  promptAction.showToast({
    message,
    bottom: 120
  });
}
