import { AiService } from '../../service/AiService';
import { showToast } from '../../common/utils/Toast';
import { SessionManager } from '../../common/storage/SessionManager';

interface ChatItem {
  role: 'user' | 'bot';
  content: string;
}

@Component
export struct AiAssistantPage {
  @State history: ChatItem[] = [];
  @State question: string = '';
  @State loading: boolean = false;
  @Consume('rootNav') rootNav: NavPathStack;

  private async ask() {
    if (!this.question.trim()) {
      showToast('请输入问题');
      return;
    }
    if (!SessionManager.hasLogin()) {
      showToast('请先登录再使用 AI 助手');
      return;
    }
    const text = this.question.trim();
    this.history = [...this.history, { role: 'user', content: text }];
    this.question = '';
    this.loading = true;
    try {
      const answer = await AiService.ask(text);
      this.history = [...this.history, { role: 'bot', content: answer ?? '我还在学习中...' }];
    } catch (err) {
      console.error('ask ai failed', err);
      showToast('AI 服务暂时不可用');
    } finally {
      this.loading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Button('返回')
            .height(34)
            .width(72)
            .backgroundColor('#F0F0F2')
            .fontColor('#111111')
            .borderRadius(16)
            .onClick(() => this.rootNav.pop())
          Text('AI 阅读助手')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 16 })
        }
        .padding({ left: 24, right: 24, top: 20, bottom: 10 })
        .width('100%')

        List() {
          if (this.history.length === 0) {
            ListItem() {
              Text('提出任何与选书、阅读、购书相关的问题，我会尽力帮助你。')
                .fontSize(14)
                .fontColor('#666666')
                .padding({ left: 16, right: 16, top: 12 })
                .width('100%')
                .textAlign(TextAlign.Center)
            }
          } else {
            ForEach(this.history, (item: ChatItem, index: number) => {
              ListItem() {
                Row() {
                  if (item.role === 'bot') {
                    Blank().flexGrow(1)
                  }
                  Text(item.content)
                    .fontSize(15)
                    .fontColor(item.role === 'user' ? Color.White : '#222222')
                    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
                    .backgroundColor(item.role === 'user' ? '#111111' : '#F1F1F1')
                    .borderRadius(16)
                  if (item.role === 'user') {
                    Blank().flexGrow(1)
                  }
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .justifyContent(item.role === 'user' ? FlexAlign.Start : FlexAlign.End)
              }
            }, (item: ChatItem, index: number) => `${index}-${item.role}`)
          }
        }
        .layoutWeight(1)
        .padding({ bottom: 20 })
        .scrollBar(BarState.Off)

        Row() {
          TextInput({ placeholder: '向番茄助手提问...', text: this.question })
            .height(44)
            .backgroundColor('#F4F4F4')
            .borderRadius(20)
            .padding({ left: 20, right: 20 })
            .flexGrow(1)
            .onChange((value: string) => this.question = value)
            .onSubmit(() => this.ask())
          Button(this.loading ? '发送中' : '发送')
            .height(44)
            .width(96)
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(16)
            .margin({ left: 12 })
            .onClick(() => this.ask())
            .enabled(!this.loading)
        }
        .padding({ left: 16, right: 16, bottom: 24 })
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }
}
