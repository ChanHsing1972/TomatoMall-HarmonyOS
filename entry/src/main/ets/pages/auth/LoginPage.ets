import { AuthService } from '../../service/AuthService';
import { showToast } from '../../common/utils/Toast';

@Component
export struct LoginPage {
  @Consume('rootNav') rootNav: NavPathStack;

  @State username: string = '';
  @State password: string = '';
  @State loading: boolean = false;
  @State statusMessage: string = '';
  @State statusPositive: boolean = true;

  private async submit() {
    const account = this.username.trim();
    const secret = this.password.trim();
    if (!account || !secret) {
      showToast('请输入账号密码');
      return;
    }
    this.username = account;
    this.password = secret;
    this.statusMessage = '';
    this.loading = true;
    try {
      await AuthService.login(account, secret);
      showToast('登录成功');
      this.statusPositive = true;
      this.statusMessage = '登录成功，正在返回我的页面';
      this.rootNav.pop();
    } catch (err) {
      console.error('login failed', err);
      showToast('登录失败，请检查账号或网络');
      this.statusPositive = false;
      this.statusMessage = '登录失败，请确认账号密码或稍后重试';
    } finally {
      this.loading = false;
    }
  }

  @Builder
  private FormInput(label: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(13)
        .fontColor('#666666')
      TextInput({ placeholder })
        .height(48)
        .backgroundColor(Color.White)
        .borderRadius(14)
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
            Column() {
              Text('欢迎回来')
                .fontSize(14)
                .fontColor('#666666')
              Text('登录番茄书城')
                .fontSize(32)
                .fontWeight(FontWeight.Bold)
                .margin({ top: 4 })
              Text('继续你的阅读旅程，发现更多好书')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ top: 12 })
                .maxLines(2)
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 36 })

            Column() {
              this.FormInput('用户名', '输入账号', this.username, (value: string) => this.username = value);
              this.FormInput('密码', '输入登录密码', this.password, (value: string) => this.password = value);

              Button(this.loading ? '登录中...' : '登录')
                .height(54)
                .width('100%')
                .margin({ top: 40 })
                .borderRadius(27)
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .shadow({ radius: 10, color: 'rgba(17,17,17,0.2)', offsetY: 4 })
                .onClick(() => this.submit())
                .enabled(!this.loading)

              Button('没有账号？创建一个')
                .height(40)
                .backgroundColor(Color.Transparent)
                .fontColor('#111111')
                .margin({ top: 12 })
                .onClick(() => this.rootNav.pushPathByName('Register', undefined))

              if (this.statusMessage.length > 0) {
                Text(this.statusMessage)
                  .fontSize(13)
                  .fontColor(this.statusPositive ? '#0A84FF' : '#FF3B30')
                  .margin({ top: 16 })
                  .textAlign(TextAlign.Center)
              }
            }
            .padding({ top: 24, bottom: 48 })
          }
          .padding({ left: 28, right: 28 })
        }
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
    .backgroundColor('#F1F3F5')
    .width('100%')
    .height('100%')
  }
}
