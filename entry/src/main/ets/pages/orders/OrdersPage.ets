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
                Text(`订单号 #${item.orderNo ?? item.id ?? ''}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(item.status ?? '')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ left: 8 })
                Blank().layoutWeight(1)
                Text(formatDate(item.createdTime))
                  .fontSize(12)
                  .fontColor('#999999')
              }
              Text(`合计 ${formatPrice(item.totalAmount ?? '0')}`)
                .fontSize(18)
                .fontColor('#FF5C00')
                .margin({ top: 8 })
              Row() {
                Button('删除订单')
                  .height(36)
                  .backgroundColor('#F0F0F0')
                  .fontColor('#111111')
                  .borderRadius(12)
                  .onClick(() => this.remove(item.id))
              }
              .margin({ top: 10 })
            }
            .padding({ left: 24, right: 24, top: 20, bottom: 20 })
            .backgroundColor(Color.White)
            .borderRadius(20)
            .width('100%')
          }
          .margin({ left: 16, right: 16, top: 12, bottom: 12 })
        }, (item: OrderItem, index: number) => `${item.id ?? index}`)
      }
      .layoutWeight(1)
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
      .backgroundColor('#F4F5F9')
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
