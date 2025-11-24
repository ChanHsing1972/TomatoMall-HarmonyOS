import { SessionManager } from '../../common/storage/SessionManager';
import { User } from '../../model/User';
import { MessageService } from '../../service/MessageService';
import { showToast } from '../../common/utils/Toast';

@Component
export struct ProfileTab {
  @Consume('rootNav') rootNav: NavPathStack;

  @State currentUser: User | undefined = SessionManager.getUser();
  @State unread: number = 0;

  aboutToAppear(): void {
    this.currentUser = SessionManager.getUser();
    if (SessionManager.hasLogin()) {
      this.loadUnread();
    } else {
      this.unread = 0;
    }
  }

  private async loadUnread() {
    try {
      this.unread = await MessageService.unreadCount();
    } catch (err) {
      console.error('load unread failed', err);
    }
  }

  private logout() {
    SessionManager.clear();
    this.currentUser = undefined;
    showToast('已退出登录');
  }

  private gotoLogin() {
    this.rootNav.pushPathByName('Login', undefined);
  }

  @Builder
  private ActionButton(title: string, desc: string, action: () => void, badge?: number) {
    Row() {
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
        Text(desc)
          .fontSize(12)
          .fontColor('#777777')
          .margin({ top: 4 })
      }
      .flexGrow(1)
      if (badge && badge > 0) {
        Text(`${badge}`)
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#FF3B30')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(12)
      }
      Image($r('app.media.layered_image'))
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain)
    }
    .padding({ left: 20, right: 20, top: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(18)
    .margin({ bottom: 12 })
    .onClick(() => action())
  }

  build() {
    Column() {
      if (!SessionManager.hasLogin()) {
        Column() {
          Text('欢迎来到番茄书城移动端')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 60 })
          Text('登录后可同步购物袋、订单、消息等数据')
            .fontSize(13)
            .fontColor('#666666')
            .margin({ top: 8 })
            .textAlign(TextAlign.Center)
            .width('80%')
          Button('登录 / 注册')
            .height(44)
            .width('60%')
            .margin({ top: 24 })
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(16)
            .onClick(() => this.gotoLogin())
        }
        .width('100%')
        .height('100%')
        .alignItems(HorizontalAlign.Center)
      } else {
        Scroll() {
          Column() {
            Column() {
              Row() {
                Image(this.currentUser?.avatar ?? '')
                  .width(70)
                  .height(70)
                  .borderRadius(35)
                  .backgroundColor('#E8E8E8')
                  .objectFit(ImageFit.Cover)
                Column() {
                  Text(this.currentUser?.name ?? '')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                  Text(this.currentUser?.email ?? this.currentUser?.username ?? '')
                    .fontSize(12)
                    .fontColor('#666666')
                    .margin({ top: 4 })
                  Text(this.currentUser?.location ?? '未设置地址')
                    .fontSize(12)
                    .fontColor('#999999')
                    .margin({ top: 2 })
                }
                .margin({ left: 16 })
              }
              .padding({ top: 24, bottom: 24, left: 24, right: 24 })
            }
            .backgroundColor(Color.White)
            .borderRadius(24)
            .margin({ top: 24, left: 16, right: 16, bottom: 24 })

            this.ActionButton('订单中心', '查看所有订单记录', () => this.rootNav.pushPathByName('Orders', undefined));
            this.ActionButton('优惠券', '领取并管理优惠券', () => this.rootNav.pushPathByName('Coupons', undefined));
            this.ActionButton('消息中心', '和客服/用户私信联系', () => this.rootNav.pushPathByName('Messages', undefined), this.unread);
            this.ActionButton('AI 阅读助手', '快速咨询选书与阅读问题', () => this.rootNav.pushPathByName('AiAssistant', undefined));

            Button('退出登录')
              .height(48)
              .width('100%')
              .backgroundColor('#FF3B30')
              .fontColor(Color.White)
              .borderRadius(18)
              .margin({ top: 20, bottom: 40 })
              .onClick(() => this.logout())
          }
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F5F9')
  }
}
