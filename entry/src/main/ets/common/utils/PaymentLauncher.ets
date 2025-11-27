import { common, Want } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';

/**
 * Launches the provided payment URL via system browser / app.
 * Falls back to showing the URL when running in Previewer.
 */
export async function launchPaymentUrl(host: Object, url?: string, title: string = '支付宝沙箱支付'): Promise<boolean> {
  if (!url || url.length === 0) {
    return false;
  }

  try {
    const context = getContext(host) as common.UIAbilityContext;
    const want: Want = {
      action: 'ohos.want.action.viewData',
      uri: url,
      parameters: {
        browser: 'system'
      }
    };
    await context.startAbility(want);
    return true;
  } catch (error) {
    console.error('launchPaymentUrl failed', JSON.stringify(error));
    try {
      promptAction.showDialog({
        title,
        message: `${url}\nPreview 模式下无法直接拉起支付宝，请复制链接在浏览器或沙箱客户端中打开完成支付。`,
        buttons: [{
          text: '知道了',
          color: '#0A84FF'
        }]
      });
    } catch (dialogError) {
      console.error('show payment fallback dialog failed', dialogError);
    }
    return false;
  }
}
