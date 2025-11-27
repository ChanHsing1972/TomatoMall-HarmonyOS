import { OrderItem, OrderProductItem } from '../../model/Order';
import { CouponItem } from '../../model/Coupon';
import { OrderService, PaymentIntent, resolvePaymentUrl } from '../../service/OrderService';
import { CouponService } from '../../service/CouponService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice, formatDate } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { normalizeAssetUrl } from '../../common/utils/Url';
import { launchPaymentUrl } from '../../common/utils/PaymentLauncher';

@Component
export struct OrderDetailPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State order: OrderItem | undefined = undefined;
  @State loading: boolean = true;
  @State paying: boolean = false;
  @State couponSheetVisible: boolean = false;
  @State couponsLoading: boolean = false;
  @State couponOperationLoading: boolean = false;
  @State couponList: CouponItem[] = [];
  private paymentRefreshTimer?: number;

  aboutToAppear(): void {
    this.loadDetail();
    this.loadUserCoupons();
  }

  aboutToDisappear(): void {
    this.clearPaymentRefreshTimer();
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
      const fallbackLoaded = await this.tryLoadOrderFromList(orderId);
      if (!fallbackLoaded) {
        showToast('加载订单详情失败');
      } else {
      }
    } finally {
      this.loading = false;
    }
  }

  private async loadUserCoupons(): Promise<void> {
    this.couponsLoading = true;
    try {
      this.couponList = await CouponService.listUser('AVAILABLE');
    } catch (err) {
      console.error('load coupons failed', err);
    } finally {
      this.couponsLoading = false;
    }
  }

  private async handleCouponSelection(coupon?: CouponItem): Promise<void> {
    if (!this.order?.id) {
      showToast('订单不存在');
      return;
    }
    this.couponOperationLoading = true;
    try {
      if (coupon?.id) {
        const couponId = Number(coupon.id);
        if (isNaN(couponId)) {
          showToast('优惠券无效');
        } else {
          await OrderService.applyCoupon(this.order.id, couponId);
          showToast('优惠券已应用');
        }
      } else {
        await OrderService.removeCoupon(this.order.id);
        showToast('已取消优惠券');
      }
      await this.loadDetail();
      await this.loadUserCoupons();
    } catch (err) {
      console.error('apply coupon failed', err);
      showToast('优惠券操作失败');
    } finally {
      this.couponOperationLoading = false;
      this.couponSheetVisible = false;
    }
  }

  private resolveCouponLabel(): string {
    if (this.order?.discountAmount) {
      return `已减 ${this.formatCurrency(this.order.discountAmount)}`;
    }
    if (this.order?.userCouponId) {
      return '已选择优惠券';
    }
    return '未使用';
  }

  private formatCurrency(value?: string | number): string {
    return `¥${formatPrice(value, '')}`;
  }

  private buildCouponDesc(coupon: CouponItem): string {
    const threshold = coupon.minimumSpend ? `满${this.formatCurrency(coupon.minimumSpend)} ` : '';
    const discount = coupon.value ? `减${this.formatCurrency(coupon.value)}` : '';
    const rawEndDate = coupon.endDate ?? '';
    const expireDate = rawEndDate.includes('T') ? rawEndDate.split('T')[0] : rawEndDate;
    const expire = expireDate.length > 0 ? `截止 ${expireDate}` : '';
    return `${threshold}${discount}${expire ? ` ・ ${expire}` : ''}`.trim();
  }

  private gotoProductDetail(productId?: string): void {
    if (!productId) {
      return;
    }
    NavigationStore.productId = productId;
    this.rootNav.pushPathByName('BookDetail', undefined);
  }

  private isPendingStatus(status?: string): boolean {
    if (!status) {
      return false;
    }
    return status === '待付款' || status === 'PENDING';
  }

  private async tryLoadOrderFromList(orderId: string): Promise<boolean> {
    try {
      const orders = await OrderService.list();
      const normalized = orderId?.trim();
      const fallback = orders.find((item: OrderItem) => {
        const idMatch = item.id !== undefined && `${item.id}` === normalized;
        const orderNoMatch = !!item.orderNo && item.orderNo === normalized;
        return idMatch || orderNoMatch;
      });
      if (fallback) {
        this.order = fallback;
        return true;
      }
      return false;
    } catch (fallbackErr) {
      console.error('fallback load order list failed', fallbackErr);
      return false;
    }
  }

  private async pay() {
    if (!this.order?.id) {
      return;
    }
    this.paying = true;
    try {
      const intent: PaymentIntent = await OrderService.pay(this.order.id.toString());
      const paymentUrl = resolvePaymentUrl(intent);
      if (!paymentUrl) {
        showToast('未获取到支付链接');
        return;
      }
      const launched = await launchPaymentUrl(this, paymentUrl, '支付宝沙箱支付');
      if (launched) {
        showToast('已跳转至支付宝沙箱');
      }
      this.schedulePaymentRefresh();
    } catch (err) {
      console.error('pay failed', err);
      showToast('支付发起失败');
    } finally {
      this.paying = false;
    }
  }

  private schedulePaymentRefresh(): void {
    this.clearPaymentRefreshTimer();
    this.paymentRefreshTimer = setTimeout(() => {
      this.loadDetail();
    }, 4000);
  }

  private clearPaymentRefreshTimer(): void {
    if (this.paymentRefreshTimer) {
      clearTimeout(this.paymentRefreshTimer);
      this.paymentRefreshTimer = undefined;
    }
  }

  @Builder
  private StatusCard(): void {
    if (this.order) {
      Row() {
        Column() {
          Text(this.order.status ?? '处理中')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text(this.order.status === '待付款' ? '请尽快完成支付' : '感谢您的购买')
            .fontSize(14)
            .fontColor('rgba(255,255,255,0.8)')
            .margin({ top: 8 })
        }
        .alignItems(HorizontalAlign.Start)
        
        Blank()
        
        Text(this.order.status === '待付款' ? '💳' : '📦')
          .fontSize(48)
      }
      .width('100%')
      .padding(24)
      .linearGradient({
        angle: 135,
        colors: this.order.status === '待付款' ? [[0xFF6B3D, 0.0], [0xFF3D3D, 1.0]] : [[0x111111, 0.0], [0x333333, 1.0]]
      })
      .borderRadius(16)
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.15)', offsetY: 5 })
    }
  }

  @Builder
  private AddressCard(): void {
    if (this.order?.shippingAddress) {
      Column() {
        Row() {
          Text('📍')
            .fontSize(24)
            .margin({ right: 16 })
          Column() {
            Row() {
              Text(this.order!.shippingAddress!.name ?? '')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111111')
              Text(this.order!.shippingAddress!.telephone ?? '')
                .fontSize(16)
                .fontColor('#666666')
                .margin({ left: 12 })
            }
            Text(this.order!.shippingAddress!.address ?? '')
              .fontSize(15)
              .fontColor('#333333')
              .margin({ top: 8 })
              .maxLines(2)
              .lineHeight(22)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 16 })
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  @Builder
  private ProductList(): void {
    if (this.order?.items) {
      Column() {
        Text('商品信息')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ bottom: 16 })
          .width('100%')

        ForEach(this.order!.items!, (item: OrderProductItem, index: number) => {
          Row() {
            Image(item.cover ? (normalizeAssetUrl(item.cover) ?? $r('app.media.startIcon')) : $r('app.media.startIcon'))
              .width(72)
              .height(96)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .margin({ right: 16 })
              .backgroundColor('#F5F5F5')
            
            Column() {
              Text(item.title ?? '')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#111111')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .lineHeight(20)
              
              Blank()
              
              Row() {
                Text(`¥${item.price}`)
                  .fontSize(16)
                  .fontColor('#111111')
                  .fontWeight(FontWeight.Bold)
                Blank()
                Text(`x${item.quantity}`)
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .width('100%')
            }
            .layoutWeight(1)
            .height(96)
            .alignItems(HorizontalAlign.Start)
          }
          .padding({ top: 16, bottom: 16 })
          .onClick(() => this.gotoProductDetail(item.productId))
          .border({ width: { bottom: index === (this.order!.items!.length ?? 0) - 1 ? 0 : 0.5 }, color: '#F5F5F5' })
        }, (item: OrderProductItem, index: number) => `${index}`)
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 16 })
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

        Divider()
          .color('#F5F5F5')
          .margin({ top: 16, bottom: 16 })

        Row() {
          Column() {
            Text('优惠券')
              .fontSize(14)
              .fontColor('#666666')
            Text(this.resolveCouponLabel())
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#111111')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Button(this.order?.userCouponId ? '更换' : '去选择')
            .height(32)
            .padding({ left: 16, right: 16 })
            .backgroundColor('#111111')
            .fontColor(Color.White)
            .borderRadius(16)
            .fontSize(13)
            .enabled(!this.couponOperationLoading)
            .onClick(() => this.couponSheetVisible = true)
        }
        .width('100%')

        Divider()
          .color('#F5F5F5')
          .margin({ top: 16, bottom: 16 })

        this.InfoRow('商品总额', this.formatCurrency(this.order.totalAmount))
        this.InfoRow('优惠金额', `-${this.formatCurrency(this.order.discountAmount ?? 0)}`)
        this.InfoRow('运费', '¥0.00')

        Divider()
          .color('#F5F5F5')
          .margin({ top: 16, bottom: 16 })

        Row() {
          Text('实付金额')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Blank()
          Text(this.formatCurrency(this.order.payAmount ?? this.order.totalAmount))
            .fontSize(26)
            .fontColor('#FF3B30')
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .margin({ top: 16, bottom: 100 })
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
    }
  }

  @Builder
  private CouponSelectorSheet(): void {
    Stack() {
      Column() {}
        .backgroundColor('rgba(0,0,0,0.3)')
        .width('100%')
        .height('100%')
        .onClick(() => {
          if (!this.couponOperationLoading) {
            this.couponSheetVisible = false;
          }
        })

      Column() {
        Row() {
          Text('选择优惠券')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Blank()
          Button('关闭')
            .height(32)
            .padding({ left: 16, right: 16 })
            .backgroundColor('#F5F5F5')
            .fontColor('#333333')
            .borderRadius(16)
            .onClick(() => (this.couponSheetVisible = false))
        }
        .width('100%')
        .padding({ bottom: 12 })

        if (this.couponOperationLoading) {
          LoadingProgress()
            .width(36)
            .height(36)
            .margin({ top: 20, bottom: 20 })
        } else if (this.couponsLoading) {
          LoadingProgress()
            .width(36)
            .height(36)
            .margin({ top: 20, bottom: 20 })
        } else if (this.couponList.length === 0) {
          Text('暂无可用优惠券')
            .fontSize(14)
            .fontColor('#666666')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 24, bottom: 24 })
        } else {
          Scroll() {
            Column() {
              ForEach(this.couponList, (coupon: CouponItem, index: number) => {
                this.CouponOption(coupon);
              }, (_: CouponItem, index: number) => `${index}`)
            }
          }
          .layoutWeight(1)
          .margin({ bottom: 12 })
        }

        Button('不使用优惠券')
          .height(40)
          .width('100%')
          .backgroundColor('#F5F5F5')
          .fontColor('#111111')
          .borderRadius(12)
          .enabled(!!this.order?.userCouponId && !this.couponOperationLoading)
          .onClick(() => this.handleCouponSelection(undefined))
      }
      .padding({ left: 20, right: 20, top: 20, bottom: 24 })
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
      .width('100%')
      .position({ y: '100%' })
      .markAnchor({ y: '100%' })
    }
    .width('100%')
    .height('100%')
      .visibility(this.couponSheetVisible ? Visibility.Visible : Visibility.None)
  }

  @Builder
  private CouponOption(coupon: CouponItem): void {
    Row() {
      Column() {
        Text(coupon.name ?? '优惠券')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#111111')
        Text(this.buildCouponDesc(coupon))
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Button('使用')
        .height(32)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(16)
        .fontSize(13)
        .enabled(!this.couponOperationLoading)
        .onClick(() => this.handleCouponSelection(coupon))
    }
    .padding({ top: 12, bottom: 12 })
    .border({ width: { bottom: 0.5 }, color: '#F0F0F0' })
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
        if (this.order && this.isPendingStatus(this.order.status)) {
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

        this.CouponSelectorSheet();
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
  }
}
