import { MessageItem } from '../../model/Message';
import { MessageService } from '../../service/MessageService';
import { SessionManager, TOKEN_KEY } from '../../common/storage/SessionManager';
import { showToast } from '../../common/utils/Toast';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct MessageCenterPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') tokenSnapshot: string = '';
  @State list: MessageItem[] = [];
  @State loading: boolean = true;

  aboutToAppear(): void {
    this.resolveMessages();
  }

  private handleTokenChange(): void {
    this.resolveMessages();
  }

  private resolveMessages(): void {
    if (this.isLoggedIn()) {
      this.loadData();
    } else {
      this.list = [];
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

  private isLoggedIn(): boolean {
    return this.tokenSnapshot !== undefined && this.tokenSnapshot.length > 0;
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

      Text('消息中心')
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
  private PageBody(): void {
    if (!this.isLoggedIn()) {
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
      List() {
        ForEach(this.list, (item: MessageItem, index: number) => {
          ListItem() {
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
              .alignItems(HorizontalAlign.Start)
              Text(item.createdTime ?? '')
                .fontSize(12)
                .fontColor('#999999')
            }
            .padding({ left: 20, right: 20, top: 16, bottom: 16 })
            .backgroundColor(Color.White)
            .borderRadius(18)
            .width('100%')
            .onClick(() => this.openConversation(item))
          }
          .margin({ left: 16, right: 16, top: 12 })
        }, (item: MessageItem, index: number) => `${item.id ?? index}`)
      }
      .layoutWeight(1)
      .padding({ bottom: 40 })
      .scrollBar(BarState.Off)
    }
  }

  build() {
    NavDestination() {
      Column() {
        this.PageHeader();
        this.PageBody();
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
