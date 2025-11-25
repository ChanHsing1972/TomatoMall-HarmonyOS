import { Product, ProductSpec } from '../../model/Product';
import { ProductService } from '../../service/ProductService';
import { CartService } from '../../service/CartService';
import { SessionManager } from '../../common/storage/SessionManager';
import { ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { CartFeedbackOverlay } from '../../common/components/CartFeedbackOverlay';

@Component
export struct BookDetailPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State product?: Product = undefined;
  @State loading: boolean = true;
  @State quantity: number = 1;
  @State error: string = '';
  @State cartFeedbackVisible: boolean = false;
  @State cartFeedbackDetail: string = '已同步至购物袋';
  private selectedProductId: string = '';
  private feedbackTimer?: number;

  aboutToAppear(): void {
    this.selectedProductId = NavigationStore.productId;
    if (!this.selectedProductId) {
      this.error = '未选择图书';
      this.loading = false;
      return;
    }
    this.fetchDetail();
  }

  private async fetchDetail() {
    this.loading = true;
    try {
      this.product = await ProductService.detail(this.selectedProductId);
      this.error = '';
    } catch (err) {
      console.error('load detail failed', err);
      this.error = '加载失败';
    } finally {
      this.loading = false;
    }
  }

  private async addToCart() {
    if (!SessionManager.hasLogin()) {
      showToast('请先登录');
      this.rootNav.pushPathByName('Login', undefined);
      return;
    }
    if (!this.product?.id) {
      return;
    }
    try {
      await CartService.add({
        productId: this.product.id,
        title: this.product.title ?? '',
        price: this.product.price,
        description: this.product.description ?? '',
        cover: this.product.cover ?? '',
        detail: this.product.detail ?? '',
        quantity: this.quantity
      });
      SessionManager.setCartBadge(SessionManager.getCartBadge() + 1);
      SessionManager.emitCartSync();
      this.triggerCartFeedback();
    } catch (err) {
      console.error('add cart from detail failed', err);
      showToast('加入购物袋失败');
    }
  }

  private toReader() {
    if (!this.product?.id) {
      return;
    }
    NavigationStore.readerProductId = this.product.id;
    NavigationStore.readerChapterId = '';
    this.rootNav.pushPathByName('Reader', undefined);
  }

  private triggerCartFeedback(): void {
    if (this.feedbackTimer) {
      clearTimeout(this.feedbackTimer);
    }
    const title = this.product?.title ?? '';
    this.cartFeedbackDetail = title.length > 0 ? `《${title}》已加入购物袋` : '已加入购物袋';
    this.cartFeedbackVisible = true;
    this.feedbackTimer = setTimeout(() => {
      this.cartFeedbackVisible = false;
      this.feedbackTimer = undefined;
    }, 2000);
  }

  private gotoCartTab(): void {
    this.cartFeedbackVisible = false;
    AppStorage.setOrCreate(ACTIVE_TAB_KEY, 2);
    this.rootNav.pop();
  }

  build() {
    NavDestination() {
      Stack() {
        Column() {
          Row() {
            Button('返回')
              .height(34)
              .width(72)
              .backgroundColor('#F0F0F2')
              .fontColor('#111111')
              .borderRadius(16)
              .onClick(() => this.rootNav.pop())
            Text(this.product?.title ?? '图书详情')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .margin({ left: 16 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .padding({ left: 24, right: 24, top: 20, bottom: 10 })

          if (this.loading) {
            LoadingProgress()
              .width(48)
              .height(48)
              .margin({ top: 120 })
          } else if (this.error) {
            Column() {
              Text(this.error)
                .fontSize(16)
                .fontColor('#666666')
              Button('重新加载')
                .margin({ top: 12 })
                .onClick(() => this.fetchDetail())
            }
            .width('100%')
            .height('100%')
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.Center)
          } else if (this.product) {
            Scroll() {
              Column() {
                Image(this.product.cover ?? '')
                  .width('100%')
                  .height(320)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(28)
                  .margin({ bottom: 24 })
                Column() {
                  Text(this.product.title ?? '')
                    .fontSize(28)
                    .fontWeight(FontWeight.Bold)
                  Text(this.product.description ?? '')
                    .fontSize(14)
                    .fontColor('#5F5F5F')
                    .margin({ top: 10 })
                  Text(formatPrice(this.product.price))
                    .fontSize(24)
                    .fontColor('#111111')
                    .fontWeight(FontWeight.Medium)
                    .margin({ top: 16 })
                  if (this.product.specifications && this.product.specifications.length > 0) {
                    Column() {
                      ForEach(this.product.specifications, (spec: ProductSpec) => {
                        Row() {
                          Text(spec.item ?? '')
                            .fontSize(13)
                            .fontColor('#888888')
                          Text(spec.value ?? '')
                            .fontSize(13)
                            .fontColor('#333333')
                            .margin({ left: 12 })
                        }
                        .margin({ top: 4 })
                      }, (spec: ProductSpec, index: number) => spec.id ?? `${index}`)
                    }
                    .margin({ top: 16 })
                  }
                  Text('图书详情')
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .margin({ top: 24, bottom: 8 })
                  Text(this.product.detail ?? '--')
                    .fontSize(14)
                    .fontColor('#4A4A4A')
                    .textAlign(TextAlign.JUSTIFY)
                }
                .padding({ left: 26, right: 26, bottom: 28 })
                .backgroundColor(Color.White)
                .borderRadius(28)
              }
              .padding({ left: 16, right: 16 })
            }
            .layoutWeight(1)

            Row() {
              Row() {
                Button('-')
                  .width(38)
                  .height(38)
                  .backgroundColor('#F4F4F6')
                  .onClick(() => {
                    if (this.quantity > 1) {
                      this.quantity -= 1;
                    }
                  })
                Text(`${this.quantity}`)
                  .width(40)
                  .textAlign(TextAlign.Center)
                  .fontSize(16)
                Button('+')
                  .width(36)
                  .height(36)
                  .backgroundColor('#111111')
                  .fontColor(Color.White)
                  .onClick(() => this.quantity += 1)
              }
              .alignItems(VerticalAlign.Center)
              .flexGrow(1)
              Button('加入购物袋')
                .height(48)
                .width(150)
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .borderRadius(18)
                .onClick(() => this.addToCart())
              Button('开始阅读')
                .height(48)
                .width(150)
                .backgroundColor('#FF6B3D')
                .fontColor(Color.White)
                .borderRadius(18)
                .margin({ left: 12 })
                .onClick(() => this.toReader())
            }
            .padding({ left: 26, right: 26, top: 14, bottom: 28 })
            .backgroundColor(Color.White)
            .borderRadius({ topLeft: 28, topRight: 28 })
          }
        }
        .backgroundColor('#F5F6FA')
        .width('100%')
        .height('100%')

        CartFeedbackOverlay({
          visible: this.cartFeedbackVisible,
          detail: this.cartFeedbackDetail,
          onPrimary: () => this.gotoCartTab()
        })
      }
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
