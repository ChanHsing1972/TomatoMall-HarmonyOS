import { CartItem } from '../../model/Cart';
import { CartService } from '../../service/CartService';
import { SessionManager, TOKEN_KEY, CART_SYNC_KEY } from '../../common/storage/SessionManager';
import { OrderPayload } from '../../model/Order';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';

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
        .fontColor('#1F1F1F')
      Text('跨设备保存心仪好书，随时继续选购。')
        .fontSize(13)
        .fontColor('#6D6D6D')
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
        .fontColor('#1F1F1F')
      Text('去发现新书或将喜欢的图书加入购物袋。')
        .fontSize(13)
        .fontColor('#6D6D6D')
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
    List() {
      ForEach(this.cartItems, (item: CartItem, index: number) => {
        ListItem() {
          Column() {
            Row() {
              Image(item.cover ?? '')
                .width(100)
                .height(132)
                .borderRadius(16)
                .objectFit(ImageFit.Cover)
                .onClick(() => this.openDetail(item.productId))
                .margin({ right: 12 })
              Column() {
                Text(item.title ?? '')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(item.description ?? '')
                  .fontSize(12)
                  .fontColor('#6D6D6D')
                  .maxLines(2)
                  .margin({ top: 6 })
                Text(formatPrice(item.price))
                  .fontSize(17)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#111111')
                  .margin({ top: 8 })
                Row() {
                  Button('-')
                    .height(36)
                    .width(36)
                    .backgroundColor('#F5F5F7')
                    .fontColor('#111111')
                    .onClick(() => this.updateQuantity(item, (item.quantity ?? 0) - 1))
                  Text(`${item.quantity ?? 0}`)
                    .width(40)
                    .textAlign(TextAlign.Center)
                    .fontSize(16)
                  Button('+')
                    .height(36)
                    .width(36)
                    .backgroundColor('#111111')
                    .fontColor(Color.White)
                    .onClick(() => this.updateQuantity(item, (item.quantity ?? 0) + 1))
                  Button('移除')
                    .height(36)
                    .backgroundColor(Color.Transparent)
                    .fontColor('#FF3B30')
                    .onClick(() => this.removeItem(item))
                }
                .margin({ top: 10 })
              }
              .flexGrow(1)
              .alignItems(HorizontalAlign.Start)
            }
          }
          .padding({ left: 20, right: 20, top: 22, bottom: 22 })
          .backgroundColor(Color.White)
          .borderRadius(26)
          .margin({ left: 18, right: 18, top: 12, bottom: 12 })
        }
      }, (item: CartItem, index: number) => item.cartItemId ?? `${index}`)
    }
    .layoutWeight(1)
  }

  @Builder
  private renderFooter(): void {
    Row() {
      Column() {
        Text('合计')
          .fontSize(12)
          .fontColor('#6D6D6D')
        Text(formatPrice(this.cartTotal))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
      }
      .flexGrow(1)
      Button('结算')
        .height(48)
        .width(160)
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(18)
        .onClick(() => this.checkout())
    }
    .padding({ left: 28, right: 28, top: 16, bottom: 28 })
    .backgroundColor(Color.White)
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
    .backgroundColor('#F5F6FA')
  }
}
