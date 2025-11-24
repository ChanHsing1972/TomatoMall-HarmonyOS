import { CartItem } from '../../model/Cart';
import { CartService } from '../../service/CartService';
import { SessionManager } from '../../common/storage/SessionManager';
import { OrderPayload } from '../../model/Order';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';

@Component
export struct CartTab {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(ACTIVE_TAB_KEY) activeTabIndex: number = 0;

  @State cartItems: CartItem[] = [];
  @State loading: boolean = false;

  aboutToAppear(): void {
    if (SessionManager.hasLogin()) {
      this.loadCart();
    } else {
      this.cartItems = [];
      SessionManager.setCartBadge(0);
    }
  }

  private async loadCart() {
    this.loading = true;
    try {
      const items = await CartService.fetchList();
      this.cartItems = items;
      SessionManager.setCartBadge(items.length);
    } catch (err) {
      console.error('load cart failed', err);
      showToast('加载购物袋失败');
    } finally {
      this.loading = false;
    }
  }

  private get totalAmount(): number {
    return this.cartItems.reduce((sum, item) => {
      const price = Number(item.price ?? 0);
      return sum + price * (item.quantity ?? 0);
    }, 0);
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
    if (!SessionManager.hasLogin()) {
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
        .fontSize(16)
        .fontColor('#555555')
        .margin({ top: 120 })
      Button('去登录')
        .height(44)
        .width('60%')
        .margin({ top: 16 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(12)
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
        .fontSize(18)
        .fontColor('#666666')
        .margin({ top: 120 })
      Button('去逛逛')
        .height(44)
        .width('60%')
        .margin({ top: 16 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(12)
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
                .width(96)
                .height(120)
                .borderRadius(12)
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
                  .fontColor('#666666')
                  .maxLines(2)
                  .margin({ top: 6 })
                Text(formatPrice(item.price))
                  .fontSize(16)
                  .fontColor('#FF5C00')
                  .margin({ top: 6 })
                Row() {
                  Button('-')
                    .height(36)
                    .width(36)
                    .backgroundColor('#F0F0F0')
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
          .padding({ left: 20, right: 20, top: 20, bottom: 20 })
          .backgroundColor(Color.White)
          .borderRadius(20)
          .margin({ left: 16, right: 16, top: 12, bottom: 12 })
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
          .fontColor('#666666')
        Text(formatPrice(this.totalAmount))
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
      }
      .flexGrow(1)
      Button('结算')
        .height(46)
        .width(140)
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(16)
        .onClick(() => this.checkout())
    }
    .padding({ left: 24, right: 24, top: 12, bottom: 24 })
    .backgroundColor(Color.White)
  }

  build() {
    Column() {
      if (!SessionManager.hasLogin()) {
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
    .backgroundColor('#F4F5F9')
  }
}
