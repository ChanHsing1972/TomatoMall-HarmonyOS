import { AuthService } from '../../service/AuthService';
import { showToast } from '../../common/utils/Toast';

@Component
export struct RegisterPage {
  @Consume('rootNav') rootNav: NavPathStack;

  @State username: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State telephone: string = '';
  @State name: string = '';
  @State email: string = '';
  @State location: string = '';
  @State loading: boolean = false;
  @State feedbackMessage: string = '';
  @State feedbackPositive: boolean = true;

  private async submit() {
    this.feedbackMessage = '';
    if (!this.username || !this.password || !this.telephone) {
      showToast('请填写完整信息');
      this.feedbackPositive = false;
      this.feedbackMessage = '请补全必填信息后再提交';
      return;
    }
    if (this.password !== this.confirmPassword) {
      showToast('两次密码不一致');
      this.feedbackPositive = false;
      this.feedbackMessage = '两次输入的密码不一致';
      return;
    }
    this.loading = true;
    try {
      await AuthService.register({
        username: this.username,
        password: this.password,
        telephone: this.telephone,
        name: this.name,
        email: this.email,
        location: this.location,
        role: 'user'
      });
      showToast('注册成功，请登录');
      this.feedbackPositive = true;
      this.feedbackMessage = '注册成功，正在返回登录';
      this.rootNav.pop();
    } catch (err) {
      console.error('register failed', err);
      showToast('注册失败，请稍后重试');
      this.feedbackPositive = false;
      this.feedbackMessage = '注册失败，请稍后重试';
    } finally {
      this.loading = false;
    }
  }

  @Builder
  private Input(label: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#111111')
        .margin({ bottom: 8 })
      TextInput({ placeholder: placeholder })
        .height(52)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .padding({ left: 20, right: 20 })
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
      Stack() {

        Column() {
          Scroll() {
            Column() {
              Column() {
                Text('创建账号')
                  .fontSize(16)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })
                Text('注册番茄书城')
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#111111')
                Text('填写基础资料，开始云端阅读体验。')
                  .fontSize(14)
                  .fontColor('#999999')
                  .margin({ top: 12 })
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
              .padding({ top: 60 })

              Column() {
                this.Input('用户名', '请输入用户名', this.username, (v) => this.username = v);
                this.Input('手机号', '用于找回密码', this.telephone, (v) => this.telephone = v);
                this.Input('昵称', '展示昵称', this.name, (v) => this.name = v);
                this.Input('邮箱', '可选项', this.email, (v) => this.email = v);
                this.Input('所在城市', '收货地址', this.location, (v) => this.location = v);
                this.Input('密码', '设置登录密码', this.password, (v) => this.password = v);
                this.Input('确认密码', '再次输入密码', this.confirmPassword, (v) => this.confirmPassword = v);
                
                Button(this.loading ? '提交中...' : '注册')
                  .height(54)
                  .width('100%')
                  .margin({ top: 48, bottom: 48 })
                  .backgroundColor('#111111')
                  .fontColor(Color.White)
                  .borderRadius(27)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .shadow({ radius: 10, color: 'rgba(17,17,17,0.2)', offsetY: 4 })
                  .onClick(() => this.submit())
                  .enabled(!this.loading)

                if (this.feedbackMessage.length > 0) {
                  Text(this.feedbackMessage)
                    .fontSize(14)
                    .fontColor(this.feedbackPositive ? '#00B578' : '#FF3B30')
                    .margin({ top: 12 })
                    .textAlign(TextAlign.Center)
                }
              }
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
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}
