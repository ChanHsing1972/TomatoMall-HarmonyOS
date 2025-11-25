import { SessionManager, USER_KEY, TOKEN_KEY } from '../../common/storage/SessionManager';
import { User } from '../../model/User';
import { MessageService } from '../../service/MessageService';
import { showToast } from '../../common/utils/Toast';
import { normalizeAssetUrl } from '../../common/utils/Url';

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

  private gotoEditProfile() {
    this.rootNav.pushPathByName('ProfileEdit', undefined);
  }

  @Builder
  private ActionButton(title: string, desc: string, action: () => void, badge?: number) {
    Row() {
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
        Text(desc)
          .fontSize(12)
          .fontColor('#8E8E93')
          .margin({ top: 4 })
      }
      .flexGrow(1)
      .alignItems(HorizontalAlign.Start)
      if (badge && badge > 0) {
        Text(`${badge}`)
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#FF3B30')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(12)
          .margin({ right: 8 })
      }
      Text('>')
        .fontColor('#8E8E93')
        .fontSize(16)
    }
    .padding({ left: 20, right: 20, top: 18, bottom: 18 })
    .backgroundColor('#1C1C1E')
    .borderRadius(12)
    .width('100%')
    .onClick(() => action())
  }

  build() {
    Column() {
      if (!this.isLoggedIn()) {
        Column() {
          Text('欢迎来到番茄书城')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 80 })
          Text('登录后即可同步收藏、订单、消息。')
            .fontSize(14)
            .fontColor('#8E8E93')
            .margin({ top: 12 })
            .textAlign(TextAlign.Center)
            .width('80%')
          Button('登录 / 注册')
            .height(48)
            .width('70%')
            .margin({ top: 28 })
            .backgroundColor('#0A84FF')
            .fontColor(Color.White)
            .borderRadius(12)
            .onClick(() => this.gotoLogin())
        }
        .width('100%')
        .height('100%')
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ space: 12 }) {
          ListItem() {
            Column() {
              Row() {
                Image(normalizeAssetUrl(this.currentUser?.avatar) ?? '')
                  .width(74)
                  .height(74)
                  .borderRadius(37)
                  .backgroundColor('#2C2C2E')
                  .objectFit(ImageFit.Cover)
                Column() {
                  Text(this.currentUser?.name ?? this.currentUser?.username ?? '')
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                  Text(this.currentUser?.email ?? '')
                    .fontSize(13)
                    .fontColor('#8E8E93')
                    .margin({ top: 6 })
                  Text(this.currentUser?.location ?? '未设置地址')
                    .fontSize(12)
                    .fontColor('#636366')
                    .margin({ top: 2 })
                }
                .margin({ left: 18 })
                .alignItems(HorizontalAlign.Start)
              }
              .padding({ top: 28, bottom: 28, left: 24, right: 24 })
              .width('100%')

              Button('编辑资料')
                .height(40)
                .width(120)
                .backgroundColor('#2C2C2E')
                .fontColor(Color.White)
                .borderRadius(12)
                .margin({ top: 8, bottom: 20 })
                .onClick(() => this.gotoEditProfile())
            }
            .backgroundColor('#1C1C1E')
            .borderRadius(12)
            .width('100%')
          }

          ListItem() {
            this.ActionButton('订单中心', '查看所有订单记录', () => this.rootNav.pushPathByName('Orders', undefined));
          }
          ListItem() {
            this.ActionButton('优惠券', '领取并管理优惠券', () => this.rootNav.pushPathByName('Coupons', undefined));
          }
          ListItem() {
            this.ActionButton('消息中心', '和客服/用户私信联系', () => this.rootNav.pushPathByName('Messages', undefined), this.unread);
          }
          ListItem() {
            this.ActionButton('AI 阅读助手', '快速咨询选书与阅读问题', () => this.rootNav.pushPathByName('AiAssistant', undefined));
          }

          ListItem() {
            Button('退出登录')
              .height(50)
              .width('100%')
              .backgroundColor('#1C1C1E')
              .fontColor('#FF3B30')
              .borderRadius(12)
              .margin({ top: 20, bottom: 44 })
              .onClick(() => this.logout())
          }
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
