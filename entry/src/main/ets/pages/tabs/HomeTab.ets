import { Advertisement } from '../../model/Ad';
import { Product } from '../../model/Product';
import { AdService } from '../../service/AdService';
import { ProductService } from '../../service/ProductService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { SEARCH_KEY, ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct HomeTab {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(ACTIVE_TAB_KEY) activeTabIndex: number = 0;
  @StorageLink(SEARCH_KEY) sharedKeyword: string = '';

  @State ads: Advertisement[] = [];
  @State products: Product[] = [];
  @State loading: boolean = false;

  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    if (this.ads.length === 0) {
      this.loadData();
    }
  }

  private async loadData(): Promise<void> {
    this.loading = true;
    try {
      this.ads = await AdService.list();
      const list = await ProductService.list();
      const limit = list.length > 6 ? 6 : list.length;
      const sliced: Product[] = [];
      for (let i = 0; i < limit; i++) {
        sliced.push(list[i]);
      }
      this.products = sliced;
    } catch (error) {
      console.error('load home data failed', error);
      showToast('加载数据失败，请稍后再试');
    } finally {
      this.loading = false;
    }
  }

  private toLibrary(): void {
    this.activeTabIndex = 1;
  }

  private search(): void {
    const keyword = this.sharedKeyword.trim();
    this.sharedKeyword = keyword;
    this.activeTabIndex = 1;
  }

  private openBook(productId?: string): void {
    if (!productId) {
      return;
    }
    NavigationStore.productId = productId;
    this.rootNav.pushPathByName('BookDetail', undefined);
  }

  @Builder
  private buildHero(): void {
    Column() {
      Text('番茄书城')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)
        .margin({ top: 12 })
      Text('随时随地畅读好书')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 4 })
      TextInput({ placeholder: '输入书名 / 作者 / 关键词' })
        .height(44)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding({ left: 16, right: 16 })
        .onChange((value: string) => {
          this.sharedKeyword = value;
        })
        .onSubmit(() => this.search())
      Button('搜索书库')
        .height(44)
        .borderRadius(12)
        .margin({ top: 12 })
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .onClick(() => this.search())
      Button('浏览全部书籍')
        .height(40)
        .margin({ top: 6 })
        .backgroundColor(Color.Transparent)
        .fontColor('#333333')
        .onClick(() => this.toLibrary())
    }
    .padding({ left: 24, right: 24, bottom: 24 })
    .backgroundColor('#F2F4F6')
    .borderRadius({ bottomLeft: 24, bottomRight: 24 })
  }

  @Builder
  private buildAds(): void {
    if (this.ads.length === 0) {
      Column() {
        Text('暂无推荐内容')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 24 })
      }
      .width('100%')
    } else {
      Swiper() {
        ForEach(this.ads, (item: Advertisement, index: number) => {
          Column() {
            Image(item.imgUrl ?? '')
              .width('100%')
              .height(180)
              .borderRadius(16)
              .objectFit(ImageFit.Cover)
            Text(item.title ?? '')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 8 })
            Text(item.content ?? '')
              .fontSize(12)
              .fontColor('#666666')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .backgroundColor(Color.White)
          .borderRadius(18)
          .onClick(() => this.openBook(item.productId))
        }, (_: Advertisement, index: number) => `${index}`)
      }
      .autoPlay(true)
      .loop(true)
      .height(260)
      .margin({ top: 16 })
    }
  }

  @Builder
  private buildProducts(): void {
    if (this.products.length === 0) {
      Column() {
        Text('暂无精选书籍')
          .fontColor('#999999')
          .fontSize(14)
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 20 })
      }
      .width('100%')
    } else {
      Column() {
        ForEach(this.products, (item: Product, index: number) => {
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
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(item.description ?? '')
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(2)
                .margin({ top: 4 })
              Text(formatPrice(item.price ?? '0'))
                .fontSize(16)
                .fontColor('#FF5C00')
                .margin({ top: 6 })
              Button('查看详情')
                .height(32)
                .margin({ top: 8 })
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .onClick(() => this.openBook(item.id))
            }
            .flexGrow(1)
          }
          .padding({ left: 16, right: 16, top: 16, bottom: 16 })
          .backgroundColor(Color.White)
          .borderRadius(20)
          .margin({ bottom: 12 })
        }, (_: Product, index: number) => `${index}`)
      }
      .padding({ left: 16, right: 16 })
    }
  }

  build() {
    Column() {
      Scroll(this.scroller) {
        Column() {
          this.buildHero();
          this.buildAds();
          Row() {
            Text('精品好书')
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
            Button('更多')
              .fontSize(12)
              .backgroundColor(Color.Transparent)
              .fontColor('#666666')
              .onClick(() => this.toLibrary())
          }
          .padding({ left: 24, right: 24, top: 12, bottom: 4 })
          this.buildProducts();
          if (this.loading) {
            LoadingProgress()
              .width(40)
              .height(40)
              .margin({ top: 32, bottom: 32 })
          }
        }
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}
