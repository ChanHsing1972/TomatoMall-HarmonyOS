import { SessionManager } from '../../common/storage/SessionManager';
import { AuthService } from '../../service/AuthService';
import { User } from '../../model/User';
import { showToast } from '../../common/utils/Toast';
import { normalizeAssetUrl } from '../../common/utils/Url';

interface InputFieldOptions {
  isPassword?: boolean;
  inputType?: InputType;
}

@Component
export struct ProfileEditPage {
  @Consume('rootNav') rootNav: NavPathStack;

  @State name: string = '';
  @State email: string = '';
  @State telephone: string = '';
  @State location: string = '';
  @State password: string = '';
  @State saving: boolean = false;
  @State avatar: string = '';
  @State avatarPickerVisible: boolean = false;
  @State customAvatarInput: string = '';

  private presetAvatars: string[] = [
    'https://api.dicebear.com/7.x/avataaars/svg?seed=Nova',
    'https://api.dicebear.com/7.x/avataaars/svg?seed=Lucky',
    'https://api.dicebear.com/7.x/avataaars/svg?seed=River',
    'https://api.dicebear.com/7.x/avataaars/svg?seed=Atlas'
  ];

  aboutToAppear(): void {
    this.loadAndPopulate();
  }

  private async loadAndPopulate(): Promise<void> {
    this.populateFromUser();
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
    this.avatar = user?.avatar || '';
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
        avatar: this.avatar,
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
          avatar: payload.avatar ?? user.avatar,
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
      this.avatarPickerVisible = false;
      this.password = '';
      this.rootNav.pop();
    } catch (error) {
      console.error('update profile failed', error);
      showToast('更新失败，请稍后重试');
    } finally {
      this.saving = false;
    }
  }

  private applyAvatar(url: string): void {
    const trimmed = url.trim();
    if (!trimmed) {
      showToast('头像链接无效');
      return;
    }
    this.avatar = trimmed;
    this.customAvatarInput = '';
    this.avatarPickerVisible = false;
    showToast('头像已更新，记得保存');
  }

  private useCustomAvatar(): void {
    if (!this.customAvatarInput || this.customAvatarInput.trim().length === 0) {
      showToast('请输入头像链接');
      return;
    }
    this.applyAvatar(this.customAvatarInput);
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
  private InputField(
    label: string,
    placeholder: string,
    value: string,
    onChange: (value: string) => void,
    options?: InputFieldOptions
  ) {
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
        .type(this.resolveInputType(options))
    }
    .margin({ top: 20 })
    .alignItems(HorizontalAlign.Start)
  }

  private resolveInputType(options?: InputFieldOptions): InputType {
    if (options?.isPassword) {
      return InputType.Password;
    }
    if (options?.inputType) {
      return options.inputType;
    }
    return InputType.Normal;
  }

  @Builder
  private AvatarPickerSheet(): void {
    Stack() {
      Column() {}
        .backgroundColor('rgba(0,0,0,0.3)')
        .width('100%')
        .height('100%')
        .onClick(() => (this.avatarPickerVisible = false))

      Column() {
        Row() {
          Text('选择头像')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Blank()
          Button('关闭')
            .height(32)
            .padding({ left: 16, right: 16 })
            .backgroundColor('#F5F5F5')
            .fontColor('#333333')
            .borderRadius(16)
            .onClick(() => (this.avatarPickerVisible = false))
        }
        .width('100%')
        .padding({ bottom: 12 })

        Scroll() {
          Column() {
            ForEach(this.presetAvatars, (url: string, index: number) => {
              this.AvatarOption(url, index);
            }, (url: string) => url)
          }
        }
        .layoutWeight(1)
        .margin({ bottom: 12 })

        Column() {
          Text('粘贴自定义头像链接')
            .fontSize(13)
            .fontColor('#666666')
            .width('100%')
          TextInput({ placeholder: 'https://', text: this.customAvatarInput })
            .height(44)
            .backgroundColor('#F5F5F5')
            .borderRadius(12)
            .padding({ left: 12, right: 12 })
            .fontSize(14)
            .onChange((value: string) => (this.customAvatarInput = value))
          Button('使用该链接')
            .height(40)
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(12)
            .margin({ top: 12 })
            .onClick(() => this.useCustomAvatar())
        }
        .width('100%')
      }
      .padding({ left: 20, right: 20, top: 20, bottom: 24 })
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
      .width('100%')
      .position({ y: '100%' })
      .markAnchor({ y: '100%' })
    }
    .width('100%')
    .height('100%')
    .visibility(this.avatarPickerVisible ? Visibility.Visible : Visibility.None)
  }

  @Builder
  private AvatarOption(url: string, index: number): void {
    Row() {
      Image(normalizeAssetUrl(url) ?? url)
        .width(56)
        .height(56)
        .borderRadius(28)
        .backgroundColor('#F0F0F0')
      Column() {
        Text(`内置头像 ${index + 1}`)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#111111')
        Text('点击使用即可更新头像')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      Button('使用')
        .height(32)
        .padding({ left: 20, right: 20 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(16)
        .fontSize(13)
        .onClick(() => this.applyAvatar(url))
    }
    .padding({ top: 10, bottom: 10 })
    .border({ width: { bottom: 0.5 }, color: '#F0F0F0' })
  }

  build() {
    NavDestination() {
      Stack() {
        Column() {
          this.PageHeader()
          Scroll() {
            Column() {
            // Avatar
            Column() {
              Image(normalizeAssetUrl(this.avatar) ?? $r('app.media.startIcon'))
                .width(96)
                .height(96)
                .borderRadius(48)
                .backgroundColor('#F0F0F0')
                .border({ width: 2, color: Color.White })
                .shadow({ radius: 10, color: 'rgba(0,0,0,0.08)', offsetY: 4 })
                .onClick(() => (this.avatarPickerVisible = true))
              Button('更换头像')
                .height(36)
                .padding({ left: 24, right: 24 })
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .borderRadius(18)
                .fontSize(14)
                .margin({ top: 12 })
                .onClick(() => (this.avatarPickerVisible = true))
              Text('支持选择内置头像或粘贴头像链接')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 6 })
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

            this.InputField('昵称', '例如：胡萝卜书迷', this.name, (value: string) => (this.name = value))
            this.InputField('邮箱', '例如：reader@example.com', this.email, (value: string) => (this.email = value), {
              inputType: InputType.Email
            })
            this.InputField('手机号', '请输入常用手机号', this.telephone, (value: string) => (this.telephone = value), {
              inputType: InputType.PhoneNumber
            })
            this.InputField('所在城市', '例如：上海市浦东新区', this.location, (value: string) => (this.location = value))
            this.InputField('新密码', '不修改可留空', this.password, (value: string) => (this.password = value), {
              isPassword: true
            })
            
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

        this.AvatarPickerSheet();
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
