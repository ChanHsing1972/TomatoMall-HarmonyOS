import { SessionManager } from '../../common/storage/SessionManager';
import { AuthService } from '../../service/AuthService';
import { User } from '../../model/User';
import { showToast } from '../../common/utils/Toast';

@Component
export struct ProfileEditPage {
  @Consume('rootNav') rootNav: NavPathStack;

  @State name: string = '';
  @State email: string = '';
  @State telephone: string = '';
  @State location: string = '';
  @State password: string = '';
  @State saving: boolean = false;

  aboutToAppear(): void {
    this.loadAndPopulate();
  }

  private async loadAndPopulate(): Promise<void> {
    const currentUser = SessionManager.getUser();
    if (currentUser?.username) {
      try {
        const freshUser = await AuthService.fetchProfile(currentUser.username);
        if (freshUser) {
          SessionManager.setUser(freshUser);
        }
      } catch (e) {
        console.error('fetch profile failed', e);
      }
    }
    this.populateFromUser();
  }

  private populateFromUser(): void {
    const user = SessionManager.getUser();
    this.name = user?.name || user?.username || '';
    this.email = user?.email || '';
    this.telephone = user?.telephone || '';
    this.location = user?.location || '';
  }

  private async submit(): Promise<void> {
    const user = SessionManager.getUser();
    if (!user?.username) {
      showToast('请先登录');
      return;
    }
    this.saving = true;
    try {
      const payload: Partial<User> = {
        username: user.username,
        name: this.name,
        email: this.email,
        telephone: this.telephone,
        location: this.location,
        password: this.password?.length ? this.password : undefined
      };
      await AuthService.updateProfile(payload);
      const refreshed = await AuthService.fetchProfile(user.username);
      if (refreshed) {
        SessionManager.setUser(refreshed);
      } else {
        const fallback: User = {
          id: user.id,
          username: user.username,
          name: payload.name ?? user.name,
          avatar: user.avatar,
          telephone: payload.telephone ?? user.telephone,
          password: undefined,
          location: payload.location ?? user.location,
          role: user.role,
          email: payload.email ?? user.email,
          createTime: user.createTime
        };
        SessionManager.setUser(fallback);
      }
      showToast('资料已更新');
      this.rootNav.pop();
    } catch (error) {
      console.error('update profile failed', error);
      showToast('更新失败，请稍后重试');
    } finally {
      this.saving = false;
    }
  }

  @Builder
  private PageHeader(): void {
    Stack() {
      Row() {
        Button({ type: ButtonType.Normal }) {
          // Image($r('app.media.ic_public_back'))
          Text('<')
            .fontSize(24)
            .fontColor('#111111')
            .fontWeight(FontWeight.Bold)
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .borderRadius(20)
        .onClick(() => this.rootNav.pop())
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
      .padding({ left: 16 })
      .zIndex(2)

      Text('编辑个人信息')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .textAlign(TextAlign.Center)
        .width('100%')
        .alignSelf(ItemAlign.Center)
    }
    .height(56)
    .width('100%')
    .backgroundColor(Color.White)
    .shadow({ radius: 2, color: 'rgba(0,0,0,0.05)', offsetY: 1 })
    .zIndex(1)
  }

  @Builder
  private InputField(label: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#111111')
        .margin({ bottom: 8 })
      TextInput({ placeholder: placeholder, text: value })
        .height(52)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .fontSize(16)
        .placeholderColor('#CCCCCC')
        .onChange(onChange)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.02)', offsetY: 2 })
    }
    .margin({ top: 20 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    NavDestination() {
      Column() {
        this.PageHeader()
        Scroll() {
          Column() {
            // Avatar Placeholder
            Column() {
              Image($r('app.media.startIcon')) // Use app icon as placeholder
                .width(80)
                .height(80)
                .borderRadius(40)
                .backgroundColor('#F0F0F0')
              Text('点击更换头像')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 8 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 24, bottom: 8 })

            Text('更新昵称、联系方式、地址等信息，密码留空则保持不变。')
              .fontSize(13)
              .fontColor('#666666')
              .margin({ top: 24, bottom: 16 })
              .width('100%')
              .textAlign(TextAlign.Start)

            this.InputField('昵称', SessionManager.getUser()?.name || SessionManager.getUser()?.username || '输入昵称', this.name, (value: string) => this.name = value)
            this.InputField('邮箱', SessionManager.getUser()?.email || '输入邮箱地址', this.email, (value: string) => this.email = value)
            this.InputField('手机号', SessionManager.getUser()?.telephone || '输入电话号码', this.telephone, (value: string) => this.telephone = value)
            this.InputField('所在城市', SessionManager.getUser()?.location || '输入城市/地址', this.location, (value: string) => this.location = value)
            this.InputField('新密码', '不修改可留空', this.password, (value: string) => this.password = value)
            
            Button(this.saving ? '保存中...' : '保存修改')
              .height(50)
              .width('100%')
              .margin({ top: 40, bottom: 48 })
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .borderRadius(25)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .shadow({ radius: 10, color: 'rgba(17,17,17,0.2)', offsetY: 4 })
              .onClick(() => this.submit())
              .enabled(!this.saving)
          }
          .padding({ left: 24, right: 24 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F7F7F8')
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F7F8')
  }
}
