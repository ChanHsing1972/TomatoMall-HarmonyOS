import { MessageItem } from '../../model/Message';
import { MessageService } from '../../service/MessageService';
import { SessionManager } from '../../common/storage/SessionManager';
import { showToast } from '../../common/utils/Toast';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct ConversationPage {
  @State list: MessageItem[] = [];
  @State content: string = '';
  @State loading: boolean = true;
  @State displayName: string = '私信';
  private targetUserId: number = 0;

  aboutToAppear(): void {
    this.targetUserId = NavigationStore.conversationUserId;
    this.displayName = NavigationStore.conversationUserName || '私信';
    if (!this.targetUserId) {
      showToast('未选择会话用户');
      this.loading = false;
      return;
    }
    if (SessionManager.hasLogin()) {
      this.loadData();
    } else {
      showToast('请先登录');
      this.loading = false;
    }
  }

  private async loadData() {
    if (!this.targetUserId) {
      this.loading = false;
      return;
    }
    this.loading = true;
    try {
      this.list = await MessageService.conversation(this.targetUserId);
    } catch (err) {
      console.error('load conversation failed', err);
      showToast('加载会话失败');
    } finally {
      this.loading = false;
    }
  }

  private async sendMessage() {
    if (!this.content || !this.targetUserId) {
      return;
    }
    try {
      await MessageService.sendMessage(this.targetUserId, this.content);
      this.content = '';
      await this.loadData();
    } catch (err) {
      console.error('send message failed', err);
      showToast('发送失败');
    }
  }

  private selfId(): number | undefined {
    return SessionManager.getUser()?.id;
  }

  private isSelfMessage(item: MessageItem): boolean {
    const currentId = this.selfId();
    return currentId !== undefined && item.senderId === currentId;
  }

  build() {
    Column() {
      Text(this.displayName)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 12 })
        .textAlign(TextAlign.Center)
      if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 120 })
      } else {
        Scroll() {
          Column() {
            ForEach(this.list, (item: MessageItem, index: number) => {
              Row() {
                if (this.isSelfMessage(item)) {
                  Blank().flexGrow(1)
                }
                Column() {
                  Text(item.content ?? '')
                    .fontSize(15)
                    .fontColor(this.isSelfMessage(item) ? Color.White : '#222222')
                    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
                    .backgroundColor(this.isSelfMessage(item) ? '#111111' : '#F1F1F1')
                    .borderRadius(16)
                  Text(item.createdTime ?? '')
                    .fontSize(10)
                    .fontColor('#999999')
                    .margin({ top: 4 })
                }
                if (!this.isSelfMessage(item)) {
                  Blank().flexGrow(1)
                }
              }
              .padding({ left: 24, right: 24, top: 6, bottom: 6 })
              .justifyContent(this.isSelfMessage(item) ? FlexAlign.End : FlexAlign.Start)
            }, (item: MessageItem, index: number) => `${item.id ?? index}`)
          }
          .padding({ bottom: 80 })
        }
        .layoutWeight(1)

        Row() {
          TextInput({ placeholder: '输入消息...' })
            .height(44)
            .backgroundColor('#F4F4F4')
            .borderRadius(20)
            .padding({ left: 16, right: 16 })
            .flexGrow(1)
            .onChange((value: string) => this.content = value)
          Button('发送')
            .height(44)
            .width(80)
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(16)
            .margin({ left: 12 })
            .onClick(() => this.sendMessage())
        }
        .padding({ left: 16, right: 16, bottom: 24 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}
