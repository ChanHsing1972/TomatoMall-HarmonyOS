import { Product } from '../../model/Product';
import { ProductService } from '../../service/ProductService';
import { CartService } from '../../service/CartService';
import { SessionManager } from '../../common/storage/SessionManager';
import { ACTIVE_TAB_KEY, SEARCH_KEY } from '../../common/storage/StorageKeys';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { CartFeedbackOverlay } from '../../common/components/CartFeedbackOverlay';
import { normalizeAssetUrl } from '../../common/utils/Url';

@Component
export struct LibraryTab {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(SEARCH_KEY) sharedKeyword: string = '';
  @StorageLink(ACTIVE_TAB_KEY) activeTabIndex: number = 0;

  @State products: Product[] = [];
  @State loading: boolean = false;
  @State keyword: string = '';
  @State cartFeedbackVisible: boolean = false;
  @State cartFeedbackDetail: string = '稍后可在购物袋查看';
  @State @Watch('handleCartFeedbackActionTokenChange') cartFeedbackActionToken: number = 0;

  private listScroller: Scroller = new Scroller();
  private feedbackTimer?: number;

  aboutToAppear(): void {
    this.keyword = this.sharedKeyword;
    if (this.products.length === 0) {
      this.loadProducts(this.keyword);
    }
  }

  private async loadProducts(keyword?: string): Promise<void> {
    this.loading = true;
    try {
      const trimmed = keyword ? keyword.trim() : '';
      if (trimmed.length > 0) {
        this.products = await ProductService.search(trimmed);
      } else {
        this.products = await ProductService.list();
      }
    } catch (error) {
      console.error('load library failed', error);
      showToast('获取书库失败');
    } finally {
      this.loading = false;
    }
  }

  private async addToCart(item: Product): Promise<void> {
    if (!SessionManager.hasLogin()) {
      showToast('请先登录');
      this.rootNav.pushPathByName('Login', undefined);
      return;
    }
    try {
      await CartService.add({
        productId: item.id,
        title: item.title,
        price: item.price,
        description: item.description,
        cover: item.cover,
        detail: item.detail,
        quantity: 1
      });
      SessionManager.setCartBadge(SessionManager.getCartBadge() + 1);
      SessionManager.emitCartSync();
      this.triggerCartFeedback(item.title);
    } catch (error) {
      console.error('add cart failed', error);
      showToast('加入购物袋失败');
    }
  }

  private openDetail(productId?: string): void {
    if (!productId) {
      return;
    }
    NavigationStore.productId = productId;
    this.rootNav.pushPathByName('BookDetail', undefined);
  }

  private triggerCartFeedback(title?: string): void {
    if (this.feedbackTimer) {
      clearTimeout(this.feedbackTimer);
    }
    if (title && title.length > 0) {
      this.cartFeedbackDetail = `《${title}》已加入购物袋`;
    } else {
      this.cartFeedbackDetail = '已加入购物袋';
    }
    this.cartFeedbackVisible = true;
    this.feedbackTimer = setTimeout(() => {
      this.cartFeedbackVisible = false;
      this.feedbackTimer = undefined;
    }, 2000);
  }

  private viewCart(): void {
    this.cartFeedbackVisible = false;
    this.activeTabIndex = 2;
  }

  private handleCartFeedbackActionTokenChange(): void {
    if (this.cartFeedbackActionToken <= 0) {
      return;
    }
    this.viewCart();
    this.cartFeedbackActionToken = 0;
  }

  @Builder
  private renderContent(): void {
    Column() {
      Column() {
        Text('书库')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ bottom: 4 })
          .width('100%')
        
        Row() {
          TextInput({ placeholder: '搜索书库 / 作者 / 主题', text: this.keyword })
            .height(40)
            .backgroundColor(Color.White)
            .borderRadius(10)
            .padding({ left: 12, right: 12 })
            .fontColor('#111111')
            .placeholderColor('#999999')
            .layoutWeight(1)
            .onChange((value: string) => {
              this.keyword = value;
            })
            .onSubmit(() => {
              this.sharedKeyword = this.keyword;
              this.loadProducts(this.keyword);
            })
        }
        .margin({ top: 12 })
      }
      .padding({ left: 20, right: 20, top: 20, bottom: 10 })
      .backgroundColor('#F1F3F5')

      if (this.loading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .color('#111111')
          .margin({ top: 60 })
      } else {
        List({ scroller: this.listScroller, space: 12 }) {
          if (this.products.length === 0) {
            ListItem() {
              Text('没有找到匹配的书籍')
                .fontColor('#666666')
                .fontSize(14)
                .margin({ top: 60 })
                .width('100%')
                .textAlign(TextAlign.Center)
            }
          } else {
            ForEach(this.products, (item: Product, index: number) => {
              ListItem() {
                Row() {
                  Image(normalizeAssetUrl(item.cover) ?? '')
                    .width(80)
                    .height(110)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    .margin({ right: 16 })
                  Column() {
                    Text(item.title ?? '')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#111111')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.description ?? '')
                      .fontSize(13)
                      .fontColor('#666666')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 4 })
                      .lineHeight(18)
                      .width('100%')
                    Blank()
                    Row() {
                      Text(formatPrice(item.price ?? '0'))
                        .fontSize(15)
                        .fontColor('#0A84FF')
                        .fontWeight(FontWeight.Medium)
                      Blank().layoutWeight(1)
                      Button('加入')
                        .height(28)
                        .fontSize(12)
                        .backgroundColor('#F0F0F2')
                        .fontColor('#0A84FF')
                        .borderRadius(14)
                        .onClick(() => this.addToCart(item))
                    }
                    .width('100%')
                  }
                  .layoutWeight(1)
                  .height(110)
                  .justifyContent(FlexAlign.SpaceBetween)
                  .alignItems(HorizontalAlign.Start)
                }
                .padding(12)
                .backgroundColor(Color.White)
                .borderRadius(12)
                .width('100%')
                .onClick(() => this.openDetail(item.id))
              }
            }, (_: Product, index: number) => `${index}`)
          }
        }
        .layoutWeight(1)
        .padding({ left: 20, right: 20, bottom: 16 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  build() {
    Stack() {
      this.renderContent();
      CartFeedbackOverlay({
        visible: this.cartFeedbackVisible,
        detail: this.cartFeedbackDetail,
        primaryActionToken: this.cartFeedbackActionToken
      })
    }
    .width('100%')
    .height('100%')
  }
}
