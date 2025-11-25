import { OrderItem } from '../../model/Order';
import { OrderService } from '../../service/OrderService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice, formatDate } from '../../common/utils/Formatter';
import { TOKEN_KEY } from '../../common/storage/SessionManager';

@Component
export struct OrdersPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') tokenSnapshot: string = '';
  @State orders: OrderItem[] = [];
  @State loading: boolean = true;

  aboutToAppear(): void {
    this.refreshOrders();
  }

  private handleTokenChange(): void {
    this.refreshOrders();
  }

  private refreshOrders(): void {
    if (this.isLoggedIn()) {
      this.loadOrders();
    } else {
      this.orders = [];
      this.loading = false;
    }
  }

  private isLoggedIn(): boolean {
    return this.tokenSnapshot !== undefined && this.tokenSnapshot.length > 0;
  }

  private async loadOrders() {
    this.loading = true;
    try {
      this.orders = await OrderService.list();
    } catch (err) {
      console.error('load orders failed', err);
      showToast('获取订单失败');
    } finally {
      this.loading = false;
    }
  }

  private async remove(orderId?: number) {
    if (!orderId) {
      return;
    }
    try {
      await OrderService.delete(orderId.toString());
      showToast('订单已删除');
      await this.loadOrders();
    } catch (err) {
      console.error('remove order failed', err);
      showToast('删除失败');
    }
  }

  @Builder
  private PageHeader(): void {
    Row() {
      Button('返回')
        .height(34)
        .width(82)
        .backgroundColor('#F0F0F2')
        .fontColor('#111111')
        .borderRadius(16)
        .onClick(() => this.rootNav.pop())
      Text('订单中心')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .margin({ left: 12 })
    }
    .padding({ left: 24, right: 24, top: 20, bottom: 10 })
  }

  @Builder
  private StatusTag(status: string): void {
    Text(status)
      .fontSize(11)
      .fontColor(status === '已完成' ? '#00B578' : (status === '待付款' ? '#FF3B30' : '#666666'))
      .backgroundColor(status === '已完成' ? '#E6F8F1' : (status === '待付款' ? '#FFF0EF' : '#F5F5F5'))
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .borderRadius(4)
      .margin({ left: 8 })
  }

  @Builder
  private PageBody(): void {
    if (!this.isLoggedIn()) {
      Text('请先登录以查看订单')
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
    } else if (this.orders.length === 0) {
      Text('暂无订单记录')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 120 })
        .width('100%')
        .textAlign(TextAlign.Center)
    } else {
      List() {
        ForEach(this.orders, (item: OrderItem, index: number) => {
          ListItem() {
            Column() {
              Row() {
                Text(`订单号 ${item.orderNo ?? item.id ?? ''}`)
                  .fontSize(14)
                  .fontColor('#111111')
                  .fontWeight(FontWeight.Medium)
                this.StatusTag(item.status ?? '处理中')
                Blank().layoutWeight(1)
                Text(formatDate(item.createdTime))
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              Divider()
                .color('#F9F9F9')
                .margin({ top: 12, bottom: 12 })

              Row() {
                Column() {
                  Text('订单金额')
                    .fontSize(12)
                    .fontColor('#999999')
                  Text(formatPrice(item.totalAmount ?? '0'))
                    .fontSize(20)
                    .fontColor('#111111')
                    .fontWeight(FontWeight.Bold)
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                
                Blank().layoutWeight(1)

                Button('删除订单')
                  .height(32)
                  .backgroundColor(Color.White)
                  .fontColor('#999999')
                  .border({ width: 1, color: '#E5E5E5' })
                  .borderRadius(16)
                  .fontSize(12)
                  .onClick(() => this.remove(item.id))
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)
            }
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .width('100%')
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
          }
          .margin({ left: 16, right: 16, top: 12, bottom: 4 })
        }, (item: OrderItem, index: number) => `${item.id ?? index}`)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .padding({ bottom: 20 })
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
