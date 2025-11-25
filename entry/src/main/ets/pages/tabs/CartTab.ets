import { CartItem } from '../../model/Cart';
import { CartService } from '../../service/CartService';
import { SessionManager, TOKEN_KEY, CART_SYNC_KEY } from '../../common/storage/SessionManager';
import { OrderPayload } from '../../model/Order';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';
import { normalizeAssetUrl } from '../../common/utils/Url';

@Component
export struct CartTab {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(ACTIVE_TAB_KEY) activeTabIndex: number = 0;
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') tokenSnapshot: string = '';
  @StorageLink(CART_SYNC_KEY) @Watch('handleCartSync') cartSyncSignal: string = '';

  @State cartItems: CartItem[] = [];
  @State loading: boolean = false;
  @State cartTotal: number = 0;

  aboutToAppear(): void {
    this.refreshCartForAuthStatus();
  }

  private handleTokenChange(): void {
    this.refreshCartForAuthStatus();
  }

  private refreshCartForAuthStatus(): void {
    if (this.hasToken()) {
      this.loadCart();
      return;
    }
    this.cartItems = [];
    this.cartTotal = 0;
    SessionManager.setCartBadge(0);
  }

  private handleCartSync(): void {
    if (this.hasToken()) {
      this.loadCart();
    }
  }

  private hasToken(): boolean {
    return this.tokenSnapshot !== undefined && this.tokenSnapshot.length > 0;
  }

  private async loadCart() {
    this.loading = true;
    try {
      const summary = await CartService.fetchList();
      const items = summary.items ?? [];
      this.cartItems = items;
      this.cartTotal = this.resolveTotalAmount(summary.totalAmount, items);
      const badge = typeof summary.total === 'number' ? summary.total : this.computeBadge(items);
      SessionManager.setCartBadge(badge);
    } catch (err) {
      console.error('load cart failed', err);
      showToast('加载购物袋失败');
    } finally {
      this.loading = false;
    }
  }

  private resolveTotalAmount(value: string | number | undefined, items: CartItem[]): number {
    if (typeof value === 'number') {
      return value;
    }
    if (typeof value === 'string') {
      const numeric = Number(value);
      if (!isNaN(numeric)) {
        return numeric;
      }
    }
    return this.computeFallbackTotal(items);
  }

  private computeFallbackTotal(items: CartItem[]): number {
    return items.reduce((sum, item) => {
      const price = Number(item.price ?? 0);
      const quantity = item.quantity ?? 0;
      if (isNaN(price) || isNaN(quantity)) {
        return sum;
      }
      return sum + price * quantity;
    }, 0);
  }

  private computeBadge(items: CartItem[]): number {
    return items.reduce((sum, item) => sum + (item.quantity ?? 0), 0);
  }

  private async updateQuantity(item: CartItem, quantity: number) {
    if (!item.cartItemId) {
      return;
    }
    if (quantity <= 0) {
      await this.removeItem(item);
      return;
    }
    try {
      await CartService.update(item.cartItemId, quantity);
      showToast('数量已更新');
      await this.loadCart();
    } catch (err) {
      console.error('update quantity failed', err);
      showToast('更新失败');
    }
  }

  private async removeItem(item: CartItem) {
    if (!item.cartItemId) {
      return;
    }
    try {
      await CartService.remove(item.cartItemId);
      showToast('已移除');
      await this.loadCart();
    } catch (err) {
      console.error('remove cart item failed', err);
      showToast('移除失败');
    }
  }

  private async checkout() {
    if (!this.hasToken()) {
      showToast('请先登录');
      this.rootNav.pushPathByName('Login', undefined);
      return;
    }
    if (this.cartItems.length === 0) {
      showToast('购物袋为空');
      return;
    }
    try {
      const user = SessionManager.getUser();
      const cartIds: Array<string> = [];
      for (let i = 0; i < this.cartItems.length; i++) {
        const current = this.cartItems[i].cartItemId;
        if (current) {
          cartIds.push(current);
        }
      }
      const payload: OrderPayload = {
        cartItemIds: cartIds,
        shippingAddress: {
          name: user?.name ?? '',
          telephone: user?.telephone ?? '',
          postalCode: '000000',
          address: user?.location ?? ''
        },
        paymentMethod: 'ALIPAY'
      };
      await CartService.checkout(payload);
      showToast('结算成功');
      await this.loadCart();
      SessionManager.emitCartSync();
      this.rootNav.pushPathByName('Orders', undefined);
    } catch (err) {
      console.error('checkout failed', err);
      showToast('结算失败');
    }
  }

  private openDetail(productId?: string) {
    if (!productId) {
      return;
    }
    NavigationStore.productId = productId;
    this.rootNav.pushPathByName('BookDetail', undefined);
  }

  @Builder
  private renderLoginHint(): void {
    Column() {
      Text('登录后即可同步购物袋')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#111111')
      Text('跨设备保存心仪好书，随时继续选购。')
        .fontSize(13)
        .fontColor('#666666')
        .margin({ top: 10 })
      Button('前往登录')
        .height(46)
        .width('70%')
        .margin({ top: 24 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(16)
        .onClick(() => this.rootNav.pushPathByName('Login', undefined))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private renderEmpty(): void {
    Column() {
      Text('购物袋还是空的')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#111111')
      Text('去发现新书或将喜欢的图书加入购物袋。')
        .fontSize(13)
        .fontColor('#666666')
        .margin({ top: 8 })
        .width('80%')
        .textAlign(TextAlign.Center)
      Button('去逛逛')
        .height(46)
        .width('70%')
        .margin({ top: 20 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(16)
        .onClick(() => this.activeTabIndex = 0)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private renderCartList(): void {
    Column() {
      Text('购物袋')
        .fontSize(34)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .margin({ bottom: 4 })
        .width('100%')
      List() {
        ForEach(this.cartItems, (item: CartItem, index: number) => {
          ListItem() {
            Column() {
              Row() {
                Image(item.cover ? (normalizeAssetUrl(item.cover) ?? $r('app.media.startIcon')) : $r('app.media.startIcon'))
                  .width(90)
                  .height(120)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                  .onClick(() => this.openDetail(item.productId))
                  .margin({ right: 16 })
                
                Column() {
                  Text(item.title ?? '')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#111111')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  
                  Text(item.description ?? '')
                    .fontSize(12)
                    .fontColor('#999999')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 4 })
                    .width('100%')
                  
                  Blank().layoutWeight(1)

                  Row() {
                    Text('¥')
                      .fontSize(12)
                      .fontColor('#0A84FF')
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 2 })
                    Text(`${item.price}`)
                      .fontSize(18)
                      .fontColor('#0A84FF')
                      .fontWeight(FontWeight.Bold)
                  }
                  .alignItems(VerticalAlign.Bottom)
                }
                .layoutWeight(1)
                .height(120)
                .alignItems(HorizontalAlign.Start)
                .justifyContent(FlexAlign.Start)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              // Quantity Control
              Row() {
                Blank().layoutWeight(1)
                Row() {
                  Button('-')
                    .width(28)
                    .height(28)
                    .backgroundColor('#F5F5F5')
                    .fontColor('#111111')
                    .fontSize(14)
                    .borderRadius(6)
                    .onClick(() => this.updateQuantity(item, (item.quantity ?? 1) - 1))
                  
                  Text(`${item.quantity}`)
                    .fontSize(14)
                    .fontColor('#111111')
                    .width(32)
                    .textAlign(TextAlign.Center)
                  
                  Button('+')
                    .width(28)
                    .height(28)
                    .backgroundColor('#111111')
                    .fontColor(Color.White)
                    .fontSize(14)
                    .borderRadius(6)
                    .onClick(() => this.updateQuantity(item, (item.quantity ?? 1) + 1))
                }
                .alignItems(VerticalAlign.Center)
              }
              .width('100%')
              .margin({ top: 12 })
            }
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
          }
          .swipeAction({ end: this.SwipeDeleteButton(item) })
        }, (item: CartItem, index: number) => item.cartItemId ?? `${index}`)
      }
      .layoutWeight(1)
      .margin({ top: 12 })
      .scrollBar(BarState.Off)
      .padding({ bottom: 20 })
    }
    .padding({ left: 20, right: 20, top: 20, bottom: 10 })
    .backgroundColor('#F1F3F5')
    .layoutWeight(1)
  }

  @Builder
  private SwipeDeleteButton(item: CartItem): void {
    Button('删除')
      .backgroundColor('#FF3B30')
      .fontColor(Color.White)
      .width(80)
      .height('100%')
      .type(ButtonType.Normal)
      .onClick(() => this.removeItem(item))
  }

  @Builder
  private renderFooter(): void {
    Row() {
      Column() {
        Text('合计')
          .fontSize(12)
          .fontColor('#666666')
        Row() {
          Text('¥')
            .fontSize(14)
            .fontColor('#FF3B30')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 2 })
          Text(formatPrice(this.cartTotal, ''))
            .fontSize(24)
            .fontColor('#FF3B30')
            .fontWeight(FontWeight.Bold)
        }
        .alignItems(VerticalAlign.Bottom)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('立即结算')
        .height(44)
        .width(140)
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(22)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .shadow({ radius: 8, color: 'rgba(17,17,17,0.2)', offsetY: 4 })
        .onClick(() => this.checkout())
    }
    .padding({ left: 24, right: 24, top: 12, bottom: 34 })
    .backgroundColor(Color.White)
    .shadow({ radius: 20, color: 'rgba(0,0,0,0.05)', offsetY: -5 })
  }

  build() {
    Column() {
      if (!this.hasToken()) {
        this.renderLoginHint();
      } else if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 80 })
      } else if (this.cartItems.length === 0) {
        this.renderEmpty();
      } else {
        this.renderCartList();
        this.renderFooter();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}
