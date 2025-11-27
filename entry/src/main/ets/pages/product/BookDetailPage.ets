import { Product, ProductSpec } from '../../model/Product';
import { ProductService } from '../../service/ProductService';
import { CartService } from '../../service/CartService';
import { SessionManager } from '../../common/storage/SessionManager';
import { ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { CartFeedbackOverlay } from '../../common/components/CartFeedbackOverlay';
import { normalizeAssetUrl } from '../../common/utils/Url';

@Component
export struct BookDetailPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State product?: Product = undefined;
  @State loading: boolean = true;
  @State quantity: number = 1;
  @State error: string = '';
  @State cartFeedbackVisible: boolean = false;
  @State cartFeedbackDetail: string = '已同步至购物袋';
  @State @Watch('handleCartFeedbackActionTokenChange') cartFeedbackActionToken: number = 0;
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

  private handleCartFeedbackActionTokenChange(): void {
    if (this.cartFeedbackActionToken <= 0) {
      return;
    }
    this.gotoCartTab();
    this.cartFeedbackActionToken = 0;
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

            Text(this.product?.title ?? '图书详情')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .textAlign(TextAlign.Center)
              .width('60%')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .alignSelf(ItemAlign.Center)
          }
          .height(56)
          .width('100%')
          .backgroundColor(Color.White)
          .shadow({ radius: 2, color: 'rgba(0,0,0,0.05)', offsetY: 1 })
          .zIndex(1)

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
                // Cover Image with Shadow
                Column() {
                  Image(this.product.cover ? (normalizeAssetUrl(this.product.cover) ?? $r('app.media.startIcon')) : $r('app.media.startIcon'))
                    .width(180)
                    .height(260)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(12)
                    .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)', offsetY: 10 })
                }
                .width('100%')
                .alignItems(HorizontalAlign.Center)
                .margin({ top: 24, bottom: 32 })

                // Info Card
                Column() {
                  Text(this.product.title ?? '')
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#111111')
                    .textAlign(TextAlign.Start)
                    .width('100%')
                  
                  Text(this.product.description ?? '')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ top: 8 })
                    .width('100%')
                    .lineHeight(20)

                  Row() {
                    Text('¥')
                      .fontSize(16)
                      .fontColor('#0A84FF')
                      .fontWeight(FontWeight.Bold)
                      .margin({ bottom: 4 })
                    Text(`${this.product.price}`)
                      .fontSize(28)
                      .fontColor('#0A84FF')
                      .fontWeight(FontWeight.Bold)
                  }
                  .alignItems(VerticalAlign.Bottom)
                  .margin({ top: 16 })
                  .width('100%')

                  Divider()
                    .color('#F0F0F0')
                    .margin({ top: 20, bottom: 20 })

                  if (this.product.specifications && this.product.specifications.length > 0) {
                    Column() {
                      ForEach(this.product.specifications, (spec: ProductSpec) => {
                        Row() {
                          Text(spec.item ?? '')
                            .fontSize(14)
                            .fontColor('#999999')
                            .width(80)
                          Text(spec.value ?? '')
                            .fontSize(14)
                            .fontColor('#333333')
                            .layoutWeight(1)
                        }
                        .margin({ top: 8 })
                        .width('100%')
                      }, (spec: ProductSpec, index: number) => spec.id ?? `${index}`)
                    }
                  }

                  Text('图书详情')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .margin({ top: 32, bottom: 12 })
                    .width('100%')
                  
                  Text(this.product.detail ?? '--')
                    .fontSize(15)
                    .fontColor('#444444')
                    .lineHeight(26)
                    .textAlign(TextAlign.Start)
                    .width('100%')
                }
                .padding(24)
                .backgroundColor(Color.White)
                .borderRadius({ topLeft: 24, topRight: 24 })
                .width('100%')
                .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetY: -5 })
              }
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)

            // Bottom Action Bar
            Row() {
              Row() {
                Button('-')
                  .width(40)
                  .height(40)
                  .backgroundColor('#F5F5F5')
                  .fontColor('#111111')
                  .fontSize(16)
                  .borderRadius(8)
                  .onClick(() => {
                    if (this.quantity > 1) {
                      this.quantity -= 1;
                    }
                  })
                Text(`${this.quantity}`)
                  .width(40)
                  .textAlign(TextAlign.Center)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Button('+')
                  .width(40)
                  .height(40)
                  .backgroundColor('#111111')
                  .fontColor(Color.White)
                  .fontSize(16)
                  .borderRadius(8)
                  .onClick(() => this.quantity += 1)
              }
              .alignItems(VerticalAlign.Center)
              .margin({ right: 16 })
              
              Button('加入购物袋')
                .height(44)
                .layoutWeight(1)
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .borderRadius(22)
                .fontSize(14)
                .onClick(() => this.addToCart())
              
              // Button('立即阅读')
              //   .height(44)
              //   .layoutWeight(1)
              //   .backgroundColor('#FF6B3D')
              //   .fontColor(Color.White)
              //   .borderRadius(22)
              //   .fontSize(14)
              //   .margin({ left: 12 })
              //   .onClick(() => this.toReader())
            }
            .padding({ left: 20, right: 20, top: 12, bottom: 34 })
            .backgroundColor(Color.White)
            .shadow({ radius: 20, color: 'rgba(0,0,0,0.05)', offsetY: -5 })
          }
        }
        .backgroundColor('#F1F3F5')
        .width('100%')
        .height('100%')

        CartFeedbackOverlay({
          visible: this.cartFeedbackVisible,
          detail: this.cartFeedbackDetail,
          primaryActionToken: this.cartFeedbackActionToken
        })
      }
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
