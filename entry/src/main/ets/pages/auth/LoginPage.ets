import { AuthService } from '../../service/AuthService';
import { showToast } from '../../common/utils/Toast';

@Component
export struct LoginPage {
  @Consume('rootNav') rootNav: NavPathStack;

  @State username: string = '';
  @State password: string = '';
  @State loading: boolean = false;

  private async submit() {
    if (!this.username || !this.password) {
      showToast('请输入账号密码');
      return;
    }
    this.loading = true;
    try {
      await AuthService.login(this.username, this.password);
      showToast('登录成功');
      this.rootNav.pop();
    } catch (err) {
      console.error('login failed', err);
      showToast('登录失败，请检查账号或网络');
    } finally {
      this.loading = false;
    }
  }

  build() {
    Column() {
      Text('登录番茄书城')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })
      Text('欢迎回来，继续你的阅读旅程')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 8, bottom: 24 })

      TextInput({ placeholder: '用户名' })
        .height(48)
        .backgroundColor('#F4F4F4')
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .onChange((value: string) => this.username = value)
      TextInput({ placeholder: '密码' })
        .height(48)
        .backgroundColor('#F4F4F4')
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .margin({ top: 12 })
        .onChange((value: string) => this.password = value)

      Button(this.loading ? '登录中...' : '登录')
        .height(48)
        .margin({ top: 24 })
        .borderRadius(14)
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .onClick(() => this.submit())
        .enabled(!this.loading)

      Button('没有账号？前往注册')
        .height(40)
        .backgroundColor(Color.Transparent)
        .fontColor('#111111')
        .margin({ top: 12 })
        .onClick(() => this.rootNav.pushPathByName('Register', undefined))
    }
    .padding({ left: 32, right: 32 })
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}
