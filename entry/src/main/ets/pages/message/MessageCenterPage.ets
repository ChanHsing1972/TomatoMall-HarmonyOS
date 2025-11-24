import { MessageItem } from '../../model/Message';
import { MessageService } from '../../service/MessageService';
import { SessionManager } from '../../common/storage/SessionManager';
import { showToast } from '../../common/utils/Toast';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct MessageCenterPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State list: MessageItem[] = [];
  @State loading: boolean = true;

  aboutToAppear(): void {
    if (SessionManager.hasLogin()) {
      this.loadData();
    } else {
      this.loading = false;
    }
  }

  private async loadData() {
    this.loading = true;
    try {
      this.list = await MessageService.recent();
    } catch (err) {
      console.error('load recent messages failed', err);
      showToast('加载消息失败');
    } finally {
      this.loading = false;
    }
  }

  private openConversation(item: MessageItem) {
    const currentId = this.selfId();
    const otherId = item.senderId === currentId ? item.receiverId : item.senderId;
    const otherName = item.senderId === currentId ? item.receiverName : item.senderName;
    if (!otherId) {
      showToast('无法打开会话');
      return;
    }
    NavigationStore.conversationUserId = otherId;
    NavigationStore.conversationUserName = otherName ?? '';
    this.rootNav.pushPathByName('Conversation', undefined);
  }

  private selfId(): number | undefined {
    return SessionManager.getUser()?.id;
  }

  build() {
    Column() {
      if (!SessionManager.hasLogin()) {
        Text('请登录后查看消息')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ top: 120 })
          .width('100%')
          .textAlign(TextAlign.Center)
      } else if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 120 })
      } else if (this.list.length === 0) {
        Text('暂无私信记录')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ top: 120 })
          .width('100%')
          .textAlign(TextAlign.Center)
      } else {
        Scroll() {
          Column() {
            ForEach(this.list, (item: MessageItem, index: number) => {
              Row() {
                Column() {
                  Text((item.senderId === this.selfId() ? item.receiverName : item.senderName) ?? '用户')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(item.content ?? '')
                    .fontSize(13)
                    .fontColor('#666666')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 4 })
                }
                .flexGrow(1)
                Text(item.createdTime ?? '')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .padding({ left: 20, right: 20, top: 16, bottom: 16 })
              .backgroundColor(Color.White)
              .borderRadius(18)
              .margin({ left: 16, right: 16, top: 12 })
              .onClick(() => this.openConversation(item))
            }, (item: MessageItem, index: number) => `${item.id ?? index}`)
          }
          .padding({ bottom: 40 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F5F9')
  }
}
