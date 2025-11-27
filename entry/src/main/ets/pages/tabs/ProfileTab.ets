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
  private ActionButton(title: string, desc: string, icon: string, action: () => void, badge?: number) {
    Row() {
      Text(icon)
        .fontSize(24)
        .margin({ right: 16 })
        
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#111111')
        Text(desc)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      
      if (badge && badge > 0) {
        Text(`${badge}`)
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor('#FF3B30')
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(10)
          .margin({ right: 8 })
      }
      
      Text('>')
        .fontColor('#C7C7CC')
        .fontSize(16)
    }
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .width('100%')
    .onClick(() => action())
    .shadow({ radius: 5, color: 'rgba(0,0,0,0.02)', offsetY: 2 })
  }

  build() {
    Column() {
      if (!this.isLoggedIn()) {
        Column() {
          Text('登录后即可同步个人数据')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F1F1F')
          Text('跨设备保存收藏、订单、消息。')
            .fontSize(13)
            .fontColor('#6D6D6D')
            .margin({ top: 10 })
          Button('前往登录')
            .height(46)
            .width('70%')
            .margin({ top: 24 })
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(16)
            .onClick(() => this.gotoLogin())
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ space: 12 }) {
          ListItem() {
            Column() {
              Row() {
                Image(normalizeAssetUrl(this.currentUser?.avatar) ?? '')
                  .width(80)
                  .height(80)
                  .borderRadius(40)
                  .backgroundColor('#F0F0F2')
                  .objectFit(ImageFit.Cover)
                  .border({ width: 2, color: Color.White })
                  .shadow({ radius: 10, color: 'rgba(0,0,0,0.1)', offsetY: 5 })
                  
                Column() {
                  Text(this.currentUser?.name ?? this.currentUser?.username ?? '')
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#111111')
                  Text(this.currentUser?.email ?? '')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ top: 4 })
                  
                  Row() {
                    Text('📍')
                      .fontSize(12)
                      .margin({ right: 4 })
                    Text(this.currentUser?.location ?? '未设置地址')
                      .fontSize(12)
                      .fontColor('#666666')
                  }
                  .margin({ top: 8 })
                  .backgroundColor('rgba(0,0,0,0.05)')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .borderRadius(12)
                }
                .margin({ left: 20 })
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                
                Button('编辑')
                  .height(32)
                  .fontSize(12)
                  .backgroundColor('#F0F0F2')
                  .fontColor('#111111')
                  .borderRadius(16)
                  .onClick(() => this.gotoEditProfile())
              }
              .width('100%')
            }
            .padding(24)
            .backgroundColor(Color.White)
            .borderRadius(24)
            .width('100%')
            .shadow({ radius: 20, color: 'rgba(0,0,0,0.05)', offsetY: 10 })
            .margin({ top: 12, bottom: 12 })
          }

          ListItem() {
            this.ActionButton('订单中心', '查看所有订单记录', '📦', () => this.rootNav.pushPathByName('Orders', undefined));

          }
          ListItem() {
            this.ActionButton('优惠券', '领取并管理优惠券', '🎫', () => this.rootNav.pushPathByName('Coupons', undefined));
          }
          ListItem() {
            this.ActionButton('消息中心', '和客服/用户私信联系', '💬', () => this.rootNav.pushPathByName('Messages', undefined), this.unread);
          }
          ListItem() {
            this.ActionButton('AI 阅读助手', '快速咨询选书与阅读问题', '🤖', () => this.rootNav.pushPathByName('AiAssistant', undefined));
          }

          ListItem() {
            Button('退出登录')
              .height(50)
              .width('100%')
              .backgroundColor(Color.White)
              .fontColor('#FF3B30')
              .borderRadius(12)
              .margin({ top: 40, bottom: 44 })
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
    .backgroundColor('#F1F3F5')
  }
}
