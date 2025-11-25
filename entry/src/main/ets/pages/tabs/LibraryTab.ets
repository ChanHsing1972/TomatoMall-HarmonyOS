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
        Text('书库')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 4 })
        Text('探索全站藏书，支持关键字、作者与主题搜索。')
          .fontSize(14)
          .fontColor('#6D6D6D')
          .maxLines(2)
        TextInput({ placeholder: '搜索书库 / 作者 / 主题' })
          .height(46)
          .backgroundColor(Color.White)
          .borderRadius(16)
          .padding({ left: 18, right: 18 })
          .margin({ top: 18 })
          .onChange((value: string) => {
            this.keyword = value;
          })
          .onSubmit(() => {
            this.sharedKeyword = this.keyword;
            this.loadProducts(this.keyword);
          })
        Button('开始搜索')
          .height(44)
          .margin({ top: 12 })
          .borderRadius(16)
          .backgroundColor('#111111')
          .fontColor(Color.White)
          .onClick(() => {
            this.sharedKeyword = this.keyword;
            this.loadProducts(this.keyword);
          })
      }
      .padding({ left: 26, right: 26, top: 28, bottom: 10 })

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
                      .width(92)
                      .height(128)
                      .borderRadius(16)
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
                        .fontColor('#6F6F6F')
                        .maxLines(3)
                        .margin({ top: 6 })
                      Text(formatPrice(item.price ?? '0'))
                        .fontSize(16)
                        .fontColor('#111111')
                        .fontWeight(FontWeight.Medium)
                        .margin({ top: 8 })
                      Row() {
                        Button('查看详情')
                          .height(34)
                          .backgroundColor('#F5F5F7')
                          .borderRadius(12)
                          .fontColor('#111111')
                          .onClick(() => this.openDetail(item.id))
                        Button('加入购物袋')
                          .height(34)
                          .backgroundColor('#111111')
                          .fontColor(Color.White)
                          .borderRadius(12)
                          .margin({ left: 12 })
                          .onClick(() => this.addToCart(item))
                      }
                      .margin({ top: 6 })
                    }
                    .flexGrow(1)
                  }
                }
                .padding({ left: 20, right: 20, top: 20, bottom: 20 })
                .backgroundColor(Color.White)
                .borderRadius(22)
                .margin({ left: 18, right: 18, bottom: 16 })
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
    .backgroundColor('#F5F6FA')
  }
}
