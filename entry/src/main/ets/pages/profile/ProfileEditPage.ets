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
    this.populateFromUser();
  }

  private populateFromUser(): void {
    const user = SessionManager.getUser();
    this.name = user?.name ?? '';
    this.email = user?.email ?? '';
    this.telephone = user?.telephone ?? '';
    this.location = user?.location ?? '';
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
  private InputField(label: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(13)
        .fontColor('#666666')
      TextInput({ placeholder })
        .height(46)
        .backgroundColor('#F5F5F7')
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .onChange(onChange)
    }
    .margin({ top: 18 })
  }

  build() {
    NavDestination() {
      Column() {
        Scroll() {
          Column() {
            Text('编辑个人信息')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 24, bottom: 12 })
            Text('更新昵称、联系方式、地址等信息，密码留空则保持不变。')
              .fontSize(13)
              .fontColor('#666666')
              .margin({ bottom: 16 })
            this.InputField('昵称', '输入昵称', this.name, (value: string) => this.name = value);
            this.InputField('邮箱', '输入邮箱地址', this.email, (value: string) => this.email = value);
            this.InputField('手机号', '输入电话号码', this.telephone, (value: string) => this.telephone = value);
            this.InputField('所在城市', '输入城市/地址', this.location, (value: string) => this.location = value);
            this.InputField('新密码', '不修改可留空', this.password, (value: string) => this.password = value);
            Button(this.saving ? '保存中...' : '保存修改')
              .height(48)
              .margin({ top: 32, bottom: 48 })
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .borderRadius(16)
              .onClick(() => this.submit())
              .enabled(!this.saving)
          }
          .padding({ left: 24, right: 24 })
        }
        .scrollBar(BarState.Off)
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
