import { Product } from '../../model/Product';
import { ProductService } from '../../service/ProductService';
import { CartService } from '../../service/CartService';
import { SessionManager } from '../../common/storage/SessionManager';
import { SEARCH_KEY } from '../../common/storage/StorageKeys';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct LibraryTab {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(SEARCH_KEY) sharedKeyword: string = '';

  @State products: Product[] = [];
  @State loading: boolean = false;
  @State keyword: string = '';

  private listScroller: Scroller = new Scroller();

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
      showToast('已加入购物袋');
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

  build() {
    Column() {
      Column() {
        TextInput({ placeholder: '搜索书库' })
          .height(42)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.keyword = value;
          })
          .onSubmit(() => {
            this.sharedKeyword = this.keyword;
            this.loadProducts(this.keyword);
          })
        Button('开始搜索')
          .height(40)
          .margin({ top: 8 })
          .borderRadius(10)
          .backgroundColor('#111111')
          .fontColor(Color.White)
          .onClick(() => {
            this.sharedKeyword = this.keyword;
            this.loadProducts(this.keyword);
          })
      }
      .padding({ left: 24, right: 24, top: 24, bottom: 8 })

      if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 60 })
      } else {
        Scroll(this.listScroller) {
          Column() {
            if (this.products.length === 0) {
              Text('没有找到匹配的书籍')
                .fontColor('#999999')
                .fontSize(14)
                .margin({ top: 60 })
                .width('100%')
                .textAlign(TextAlign.Center)
            } else {
              ForEach(this.products, (item: Product, index: number) => {
                Column() {
                  Row() {
                    Image(item.cover ?? '')
                      .width(90)
                      .height(120)
                      .borderRadius(12)
                      .objectFit(ImageFit.Cover)
                      .margin({ right: 16 })
                    Column() {
                      Text(item.title ?? '')
                        .fontSize(18)
                        .fontWeight(FontWeight.Medium)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(item.description ?? '')
                        .fontSize(12)
                        .fontColor('#666666')
                        .maxLines(3)
                        .margin({ top: 6 })
                      Text(formatPrice(item.price ?? '0'))
                        .fontSize(16)
                        .fontColor('#FF5C00')
                        .margin({ top: 8 })
                      Row() {
                        Button('查看详情')
                          .height(36)
                          .backgroundColor(Color.Transparent)
                          .fontColor('#111111')
                          .onClick(() => this.openDetail(item.id))
                        Button('加入购物袋')
                          .height(36)
                          .backgroundColor('#111111')
                          .fontColor(Color.White)
                          .margin({ left: 12 })
                          .onClick(() => this.addToCart(item))
                      }
                      .margin({ top: 6 })
                    }
                    .flexGrow(1)
                  }
                }
                .padding({ left: 24, right: 24, top: 20, bottom: 20 })
                .backgroundColor(Color.White)
                .borderRadius(20)
                .margin({ left: 16, right: 16, bottom: 16 })
              }, (_: Product, index: number) => `${index}`)
            }
          }
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F3F7')
  }
}
