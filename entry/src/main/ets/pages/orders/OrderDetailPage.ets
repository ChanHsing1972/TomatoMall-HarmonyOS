import { OrderItem, OrderProductItem } from '../../model/Order';
import { OrderService } from '../../service/OrderService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice, formatDate } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { normalizeAssetUrl } from '../../common/utils/Url';

@Component
export struct OrderDetailPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State order: OrderItem | undefined = undefined;
  @State loading: boolean = true;
  @State paying: boolean = false;

  aboutToAppear(): void {
    this.loadDetail();
  }

  private async loadDetail() {
    let orderId = NavigationStore.orderId;
    if (!orderId) {
      const params = this.rootNav.getParamByName('OrderDetailPage') as string[];
      if (params && params.length > 0) {
        orderId = params[0];
      }
    }

    if (!orderId) {
      showToast('订单不存在');
      this.loading = false;
      return;
    }
    this.loading = true;
    try {
      this.order = await OrderService.detail(orderId);
    } catch (err) {
      console.error('load order detail failed', err);
      showToast('加载订单详情失败');
    } finally {
      this.loading = false;
    }
  }

  private async pay() {
    if (!this.order?.id) return;
    this.paying = true;
    try {
      // Mock payment
      await new Promise<void>(resolve => setTimeout(resolve, 1000));
      await OrderService.pay(this.order!.id!.toString(), 'ALIPAY');
      showToast('支付成功');
      this.loadDetail();
    } catch (err) {
      console.error('pay failed', err);
      showToast('支付失败');
    } finally {
      this.paying = false;
    }
  }

  @Builder
  private StatusCard(): void {
    if (this.order) {
      Column() {
        Text(this.order.status ?? '处理中')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
        Text(this.order.status === '待付款' ? '请尽快完成支付' : '感谢您的购买')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 8 })
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .alignItems(HorizontalAlign.Start)
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  @Builder
  private AddressCard(): void {
    if (this.order?.shippingAddress) {
      Column() {
        Row() {
          Text('📍')
            .fontSize(20)
            .margin({ right: 12 })
          Column() {
            Row() {
              Text(this.order!.shippingAddress!.name ?? '')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#111111')
              Text(this.order!.shippingAddress!.telephone ?? '')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ left: 12 })
            }
            Text(this.order!.shippingAddress!.address ?? '')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ top: 6 })
              .maxLines(2)
          }
          .alignItems(HorizontalAlign.Start)
        }
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 12 })
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  @Builder
  private ProductList(): void {
    if (this.order?.items) {
      Column() {
        ForEach(this.order!.items!, (item: OrderProductItem, index: number) => {
          Row() {
            Image(item.cover ? (normalizeAssetUrl(item.cover) ?? $r('app.media.startIcon')) : $r('app.media.startIcon'))
              .width(60)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .margin({ right: 12 })
            
            Column() {
              Text(item.title ?? '')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#111111')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              
              Row() {
                Text(`¥${item.price}`)
                  .fontSize(14)
                  .fontColor('#0A84FF')
                Text(`x${item.quantity}`)
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ left: 8 })
              }
              .margin({ top: 8 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .padding({ top: 12, bottom: 12 })
          .border({ width: { bottom: index === (this.order!.items!.length ?? 0) - 1 ? 0 : 0.5 }, color: '#F0F0F0' })
        }, (item: OrderProductItem, index: number) => `${index}`)
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 12 })
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  @Builder
  private InfoRow(label: string, value: string, highlight: boolean = false): void {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
      Blank()
      Text(value)
        .fontSize(14)
        .fontColor(highlight ? '#0A84FF' : '#111111')
        .fontWeight(highlight ? FontWeight.Bold : FontWeight.Regular)
    }
    .width('100%')
    .margin({ top: 8, bottom: 8 })
  }

  @Builder
  private InfoCard(): void {
    if (this.order) {
      Column() {
        this.InfoRow('订单编号', this.order.orderNo ?? this.order.id?.toString() ?? '--')
        this.InfoRow('下单时间', formatDate(this.order.createdTime))
        this.InfoRow('支付方式', this.order.paymentMethod ?? '在线支付')
        Divider().color('#F0F0F0').margin({ top: 12, bottom: 12 })
        this.InfoRow('商品总额', `¥${this.order.totalAmount}`)
        this.InfoRow('实付金额', `¥${this.order.payAmount ?? this.order.totalAmount}`, true)
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 12, bottom: 100 })
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  build() {
    NavDestination() {
      Stack() {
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

            Text('订单详情')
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
            Column() {
              LoadingProgress()
                .width(48)
                .height(48)
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          } else if (this.order) {
            Scroll() {
              Column() {
                this.StatusCard();
                this.AddressCard();
                this.ProductList();
                this.InfoCard();
              }
              .padding(16)
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
          } else {
            Column() {
              Text('订单加载失败')
                .fontSize(16)
                .fontColor('#666666')
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('100%')

        // Bottom Action Bar
        if (this.order && this.order.status === '待付款') {
          Column() {
            Button(this.paying ? '支付中...' : '立即支付')
              .height(48)
              .width('100%')
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .borderRadius(24)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .onClick(() => this.pay())
              .enabled(!this.paying)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 12, bottom: 34 })
          .backgroundColor(Color.White)
          .position({ y: '100%' })
          .markAnchor({ y: '100%' })
          .shadow({ radius: 20, color: 'rgba(0,0,0,0.05)', offsetY: -5 })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
  }
}
