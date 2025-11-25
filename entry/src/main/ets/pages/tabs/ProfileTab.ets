import { SessionManager, USER_KEY, TOKEN_KEY } from '../../common/storage/SessionManager';
import { User } from '../../model/User';
import { MessageService } from '../../service/MessageService';
import { showToast } from '../../common/utils/Toast';

@Component
export struct ProfileTab {
  @Consume('rootNav') rootNav: NavPathStack;

  @StorageLink(USER_KEY) @Watch('handleStoredUserChange') storedUserSnapshot: string = '';
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') storedTokenSnapshot: string = '';

  @State currentUser: User | undefined = SessionManager.getUser();
  @State unread: number = 0;

  aboutToAppear(): void {
    this.syncUserState();
  }

  private syncUserState(): void {
    this.currentUser = this.parseUserSnapshot();
    if (!this.isLoggedIn()) {
      this.unread = 0;
      return;
    }
    this.loadUnread();
  }

  private isLoggedIn(): boolean {
    return this.storedTokenSnapshot !== undefined && this.storedTokenSnapshot.length > 0;
  }

  private parseUserSnapshot(): User | undefined {
    if (!this.storedUserSnapshot || this.storedUserSnapshot.length === 0) {
      return undefined;
    }
    try {
      return JSON.parse(this.storedUserSnapshot) as User;
    } catch (error) {
      console.error('parse user snapshot failed', error);
      return undefined;
    }
  }

  private handleStoredUserChange(): void {
    this.syncUserState();
  }

  private handleTokenChange(): void {
    this.syncUserState();
  }

  private async loadUnread() {
    if (!this.isLoggedIn()) {
      this.unread = 0;
      return;
    }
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
    .padding({ left: 20, right: 20, top: 18, bottom: 18 })
    .backgroundColor(Color.White)
    .borderRadius(22)
    .margin({ bottom: 14 })
    .onClick(() => action())
  }

  build() {
    Column() {
      if (!this.isLoggedIn()) {
        Column() {
          Text('欢迎来到番茄书城')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 80 })
          Text('登录后即可同步收藏、订单、消息。')
            .fontSize(14)
            .fontColor('#6D6D6D')
            .margin({ top: 12 })
            .textAlign(TextAlign.Center)
            .width('80%')
          Button('登录 / 注册')
            .height(48)
            .width('70%')
            .margin({ top: 28 })
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(18)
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
                  .width(74)
                  .height(74)
                  .borderRadius(37)
                  .backgroundColor('#E8E8E8')
                  .objectFit(ImageFit.Cover)
                Column() {
                  Text(this.currentUser?.name ?? this.currentUser?.username ?? '')
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                  Text(this.currentUser?.email ?? '')
                    .fontSize(13)
                    .fontColor('#6D6D6D')
                    .margin({ top: 6 })
                  Text(this.currentUser?.location ?? '未设置地址')
                    .fontSize(12)
                    .fontColor('#9C9C9C')
                    .margin({ top: 2 })
                }
                .margin({ left: 18 })
              }
              .padding({ top: 28, bottom: 28, left: 24, right: 24 })
            }
            .backgroundColor(Color.White)
            .borderRadius(28)
            .margin({ top: 28, left: 18, right: 18, bottom: 26 })

            this.ActionButton('订单中心', '查看所有订单记录', () => this.rootNav.pushPathByName('Orders', undefined));
            this.ActionButton('优惠券', '领取并管理优惠券', () => this.rootNav.pushPathByName('Coupons', undefined));
            this.ActionButton('消息中心', '和客服/用户私信联系', () => this.rootNav.pushPathByName('Messages', undefined), this.unread);
            this.ActionButton('AI 阅读助手', '快速咨询选书与阅读问题', () => this.rootNav.pushPathByName('AiAssistant', undefined));

            Button('退出登录')
              .height(50)
              .width('100%')
              .backgroundColor('#FF3B30')
              .fontColor(Color.White)
              .borderRadius(20)
              .margin({ top: 20, bottom: 44 })
              .onClick(() => this.logout())
          }
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6FA')
  }
}
