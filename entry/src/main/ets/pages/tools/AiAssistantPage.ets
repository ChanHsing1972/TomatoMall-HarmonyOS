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
    Column() {
      Text('AI 阅读助手')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24, bottom: 12 })
      Scroll() {
        Column() {
          if (this.history.length === 0) {
            Text('提出任何与选书、阅读、购书相关的问题，我会尽力帮助你。')
              .fontSize(14)
              .fontColor('#666666')
              .padding({ left: 16, right: 16, top: 12 })
          } else {
            ForEach(this.history, (item: ChatItem, index: number) => {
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
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            }, (item: ChatItem, index: number) => `${index}-${item.role}`)
          }
        }
        .padding({ bottom: 80 })
      }
      .layoutWeight(1)
      Row() {
        TextInput({ placeholder: '向番茄助手提问...' })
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
    .backgroundColor('#FFFFFF')
  }
}
