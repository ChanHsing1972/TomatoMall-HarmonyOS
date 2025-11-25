import { promptAction } from '@kit.ArkUI';

export function showToast(message: string) {
  try {
    promptAction.showToast({
      message,
      bottom: 120
    });
  } catch (error) {
    console.warn('toast failed', error);
    try {
      promptAction.showDialog({
        title: '提示',
        message,
        buttons: [{
          text: '好的',
          color: '#0A59F7'
        }]
      });
    } catch (dialogError) {
      console.error('toast fallback failed', dialogError);
    }
  }
}
