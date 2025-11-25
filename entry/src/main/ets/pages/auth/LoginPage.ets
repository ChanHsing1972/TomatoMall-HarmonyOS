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
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#111111')
        .margin({ bottom: 8 })
      
      TextInput({ placeholder })
        .height(52)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .padding({ left: 20, right: 20 })
        .fontSize(16)
        .placeholderColor('#CCCCCC')
        .onChange(onChange)
        .shadow({ radius: 8, color: 'rgba(0,0,0,0.02)', offsetY: 2 })
    }
    .margin({ top: 24 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    NavDestination() {
      Stack() {
        // Back Button

        Column() {
          Scroll() {
            Column() {
              Column() {
                Text('欢迎回来')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })
                Text('登录番茄书城')
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#111111')
                Text('继续你的阅读旅程，发现更多好书')
                  .fontSize(14)
                  .fontColor('#999999')
                  .margin({ top: 12 })
                  .maxLines(2)
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
              .padding({ top: 60 })

              Column() {
                this.FormInput('用户名', '输入账号', this.username, (value: string) => this.username = value);
                this.FormInput('密码', '输入登录密码', this.password, (value: string) => this.password = value);

                Button(this.loading ? '登录中...' : '登录')
                  .height(54)
                  .width('100%')
                  .margin({ top: 48 })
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
                  .fontColor('#666666')
                  .fontSize(14)
                  .margin({ top: 16 })
                  .onClick(() => this.rootNav.pushPathByName('Register', undefined))

                if (this.statusMessage.length > 0) {
                  Text(this.statusMessage)
                    .fontSize(14)
                    .fontColor(this.statusPositive ? '#00B578' : '#FF3B30')
                    .margin({ top: 24 })
                    .textAlign(TextAlign.Center)
                }
              }
              .margin({ top: 10 })
            }
            .padding({ left: 32, right: 32, bottom: 40 })
          }
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
  }
}
