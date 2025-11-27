import { NavigationStore } from '../../common/navigation/NavigationStore';
import { OrderItem } from '../../model/Order';
import { OrderService, PaymentIntent, resolvePaymentUrl } from '../../service/OrderService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice, formatDate } from '../../common/utils/Formatter';
import { TOKEN_KEY } from '../../common/storage/SessionManager';
import { launchPaymentUrl } from '../../common/utils/PaymentLauncher';

@Component
export struct OrdersPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') tokenSnapshot: string = '';
  @State orders: OrderItem[] = [];
  @State loading: boolean = true;
  @State payingOrderId: string = '';
  private ordersRefreshTimer?: number;

  aboutToAppear(): void {
    this.refreshOrders();
  }

  aboutToDisappear(): void {
    this.clearOrdersRefreshTimer();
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

  private openDetail(orderId?: number) {
    if (!orderId) return;
    NavigationStore.orderId = orderId.toString();
    this.rootNav.pushPathByName('OrderDetail', undefined);
  }

  private isPendingStatus(status?: string): boolean {
    if (!status) {
      return false;
    }
    return status === '待付款' || status === 'PENDING';
  }

  private isPayingOrder(item?: OrderItem): boolean {
    if (!item?.id || !this.payingOrderId || this.payingOrderId.length === 0) {
      return false;
    }
    return this.payingOrderId === item.id.toString();
  }

  private async payOrder(item: OrderItem) {
    if (!item?.id) {
      return;
    }
    const currentId = item.id.toString();
    this.payingOrderId = currentId;
    try {
      const intent: PaymentIntent = await OrderService.pay(currentId);
      const paymentUrl = resolvePaymentUrl(intent);
      if (!paymentUrl) {
        showToast('未获取到支付链接');
        return;
      }
      const launched = await launchPaymentUrl(this, paymentUrl, '支付宝沙箱支付');
      if (launched) {
        showToast('已跳转至支付宝沙箱');
      }
      this.scheduleOrdersRefresh();
    } catch (error) {
      console.error('pay order failed', error);
      showToast('支付发起失败');
    } finally {
      this.payingOrderId = '';
    }
  }

  private scheduleOrdersRefresh(): void {
    this.clearOrdersRefreshTimer();
    this.ordersRefreshTimer = setTimeout(() => {
      this.loadOrders();
    }, 4000);
  }

  private clearOrdersRefreshTimer(): void {
    if (this.ordersRefreshTimer) {
      clearTimeout(this.ordersRefreshTimer);
      this.ordersRefreshTimer = undefined;
    }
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

      Text('订单中心')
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
  private PendingPayButton(item: OrderItem, isPaying: boolean): void {
    Button(isPaying ? '拉起中...' : '立即支付')
      .height(32)
      .backgroundColor('#111111')
      .fontColor(Color.White)
      .borderRadius(16)
      .fontSize(12)
      .margin({ right: 12 })
      .enabled(!isPaying)
      .onClick(() => this.payOrder(item))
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

                if (this.isPendingStatus(item.status)) {
                  this.PendingPayButton(item, this.isPayingOrder(item));
                }

                Button('删除订单')
                  .height(32)
                  .backgroundColor(Color.White)
                  .fontColor('#999999')
                  .border({ width: 1, color: '#E5E5E5' })
                  .borderRadius(16)
                  .fontSize(12)
                  .onClick((event) => {
                    // Prevent bubbling if possible, but ArkTS doesn't have stopPropagation easily on Button
                    // Actually Button onClick consumes event usually.
                    this.remove(item.id)
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)
            }
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .width('100%')
            .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
            .onClick(() => this.openDetail(item.id))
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
