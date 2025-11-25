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

  @Consume('rootNav') rootNav: NavPathStack;

  build() {
    NavDestination() {
      Column() {
        // Header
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

          Text(this.displayName)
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
                      .fontColor(this.isSelfMessage(item) ? Color.White : '#111111')
                      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                      .backgroundColor(this.isSelfMessage(item) ? '#111111' : Color.White)
                      .borderRadius({
                        topLeft: 18,
                        topRight: 18,
                        bottomLeft: this.isSelfMessage(item) ? 18 : 4,
                        bottomRight: this.isSelfMessage(item) ? 4 : 18
                      })
                      .shadow({ radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
                    
                    Text(item.createdTime ?? '')
                      .fontSize(10)
                      .fontColor('#999999')
                      .margin({ top: 6, right: this.isSelfMessage(item) ? 4 : 0, left: this.isSelfMessage(item) ? 0 : 4 })
                      .alignSelf(this.isSelfMessage(item) ? ItemAlign.End : ItemAlign.Start)
                  }
                  if (!this.isSelfMessage(item)) {
                    Blank().flexGrow(1)
                  }
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                .justifyContent(this.isSelfMessage(item) ? FlexAlign.End : FlexAlign.Start)
              }, (item: MessageItem, index: number) => `${item.id ?? index}`)
            }
            .padding({ top: 16, bottom: 20 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)

          // Input Area
          Row() {
            TextInput({ placeholder: '输入消息...', text: this.content })
              .height(44)
              .backgroundColor('#F5F5F5')
              .borderRadius(22)
              .padding({ left: 20, right: 20 })
              .flexGrow(1)
              .onChange((value: string) => this.content = value)
              .onSubmit(() => this.sendMessage())
            
            Button('发送')
              .height(44)
              .width(72)
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .borderRadius(22)
              .margin({ left: 12 })
              .onClick(() => this.sendMessage())
              .enabled(this.content.length > 0)
              .opacity(this.content.length > 0 ? 1 : 0.5)
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 34 })
          .backgroundColor(Color.White)
          .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetY: -2 })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
