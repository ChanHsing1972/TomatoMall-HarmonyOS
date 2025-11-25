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
  @State featured: Product[] = [];
  @State trending: Product[] = [];
  @State loading: boolean = false;

  private scroller: Scroller = new Scroller();
  private readonly categories: string[] = ['小说', '人文社科', '技术', '生活方式', '少儿教育', '上新榜'];

  aboutToAppear(): void {
    if (this.ads.length === 0 && !this.loading) {
      this.loadData();
    }
  }

  private async loadData(): Promise<void> {
    this.loading = true;
    try {
      this.ads = await AdService.list();
      const list = await ProductService.list();
      this.products = list;
      this.featured = list.slice(0, Math.min(4, list.length));
      const trendingSlice = list.slice(4, 10);
      this.trending = trendingSlice.length > 0 ? trendingSlice : list.slice(0, Math.min(5, list.length));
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

  private getTrendingSource(): Product[] {
    if (this.trending.length > 0) {
      return this.trending;
    }
    return this.products;
  }

  @Builder
  private buildHero(): void {
    Column() {
      Text('番茄书城')
        .fontSize(34)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text('发现下一本心头好 · 今日推荐已更新')
        .fontSize(15)
        .fontColor('rgba(255,255,255,0.75)')
        .margin({ top: 8 })
      TextInput({ placeholder: '输入书名 / 作者 / 关键词' })
        .height(46)
        .backgroundColor('rgba(255,255,255,0.12)')
        .borderRadius(16)
        .padding({ left: 18, right: 18 })
        .margin({ top: 22 })
        .fontColor(Color.White)
        .onChange((value: string) => {
          this.sharedKeyword = value;
        })
        .onSubmit(() => this.search())
      Row() {
        Button('搜索书库')
          .height(46)
          .borderRadius(16)
          .backgroundColor('#FF6B3D')
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.search())
        Button('热榜速览')
          .height(46)
          .borderRadius(16)
          .margin({ left: 12 })
          .backgroundColor('rgba(255,255,255,0.08)')
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.toLibrary())
      }
      .margin({ top: 18 })
    }
    .padding({ left: 26, right: 26, top: 36, bottom: 32 })
    .backgroundColor('#11131A')
    .borderRadius({ bottomLeft: 32, bottomRight: 32 })
  }

  @Builder
  private buildStatHighlights(): void {
    Row() {
      this.buildStatCard('上新', `${this.featured.length} 本`, '#FDF4EC', '#F97316');
      this.buildStatCard('精选', `${this.products.length} 本`, '#ECF3FF', '#2563EB');
      this.buildStatCard('热读', `${this.trending.length} 本`, '#F3ECFF', '#7C3AED');
    }
    .padding({ left: 24, right: 24, top: 22 })
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  private buildStatCard(label: string, value: string, bg: string, fg: string): void {
    Column() {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(fg)
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
        .margin({ top: 4 })
    }
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor(bg)
    .borderRadius(16)
    .width('30%')
  }

  @Builder
  private buildCategoryStrip(): void {
    List({ space: 12 }) {
      ForEach(this.categories, (item: string, index: number) => {
        ListItem() {
          Text(item)
            .padding({ left: 18, right: 18, top: 8, bottom: 8 })
            .backgroundColor('#ECEEF2')
            .borderRadius(20)
            .fontColor('#1F1F1F')
            .onClick(() => this.toLibrary())
        }
      }, (_: string, index: number) => `${index}`)
    }
    .listDirection(Axis.Horizontal)
    .height(48)
    .padding({ left: 24, right: 24, top: 12 })
  }

  @Builder
  private buildAds(): void {
    Column() {
      if (this.ads.length === 0) {
        this.buildEmptyState('暂无推荐内容');
      } else {
        Swiper() {
          ForEach(this.ads, (item: Advertisement, index: number) => {
            Column() {
              Image(item.imgUrl ?? '')
                .width('100%')
                .height(200)
                .borderRadius(22)
                .objectFit(ImageFit.Cover)
              Column() {
                Text(item.title ?? '')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(item.content ?? '')
                  .fontSize(13)
                  .fontColor('#626262')
                  .margin({ top: 6 })
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .margin({ top: 14 })
            }
            .padding({ left: 22, right: 22, top: 18, bottom: 20 })
            .backgroundColor(Color.White)
            .borderRadius(28)
            .onClick(() => this.openBook(item.productId))
          }, (_: Advertisement, index: number) => `${index}`)
        }
        .autoPlay(true)
        .loop(true)
        .indicator(true)
        .margin({ top: 12 })
        .height(280)
      }
    }
    .padding({ left: 24, right: 24, top: 8 })
  }

  @Builder
  private buildSectionHeader(title: string, actionText: string, action: () => void): void {
    Row() {
      Text(title)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
      Blank()
        .layoutWeight(1)
      Button(actionText)
        .fontSize(12)
        .backgroundColor(Color.Transparent)
        .fontColor('#666666')
        .onClick(action)
    }
    .padding({ left: 24, right: 24, top: 12, bottom: 4 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private buildProductGrid(items: Product[]): void {
    if (items.length === 0) {
      this.buildEmptyState('暂无精选书籍');
    } else {
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(items, (item: Product, index: number) => {
          Column() {
            Image(item.cover ?? '')
              .width('100%')
              .height(160)
              .borderRadius(22)
              .objectFit(ImageFit.Cover)
            Text(item.title ?? '')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 10 })
            Text(item.description ?? '')
              .fontSize(12)
              .fontColor('#818181')
              .maxLines(2)
              .margin({ top: 4 })
            Row() {
              Text(formatPrice(item.price ?? '0'))
                .fontSize(15)
                .fontColor('#111111')
                .fontWeight(FontWeight.Medium)
              Blank().layoutWeight(1)
              Button('查看')
                .height(32)
                .borderRadius(12)
                .backgroundColor('#111111')
                .fontColor(Color.White)
                .onClick(() => this.openBook(item.id))
            }
            .margin({ top: 10 })
          }
          .padding({ left: 16, right: 16, top: 18, bottom: 18 })
          .backgroundColor(Color.White)
          .borderRadius(24)
          .width('48%')
          .margin({ bottom: 18 })
        }, (_: Product, index: number) => `${index}`)
      }
      .padding({ left: 24, right: 24, top: 10 })
    }
  }

  @Builder
  private buildTrendingList(): void {
    if (this.getTrendingSource().length === 0) {
      this.buildEmptyState('暂无热读数据');
    } else {
      Column() {
        ForEach(this.getTrendingSource(), (item: Product, index: number) => {
          Row() {
            Text(`${index + 1}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B3D')
              .margin({ right: 14 })
            Image(item.cover ?? '')
              .width(78)
              .height(104)
              .borderRadius(14)
              .objectFit(ImageFit.Cover)
              .margin({ right: 18 })
            Column() {
              Text(item.title ?? '')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(item.description ?? '')
                .fontSize(12)
                .fontColor('#6E6E6E')
                .maxLines(2)
                .margin({ top: 4 })
              Row() {
                Text(formatPrice(item.price ?? '0'))
                  .fontSize(14)
                  .fontColor('#111111')
                Button('详情')
                  .height(32)
                  .margin({ left: 12 })
                  .backgroundColor('#F5F5F7')
                  .fontColor('#111111')
                  .onClick(() => this.openBook(item.id))
              }
              .margin({ top: 8 })
            }
            .flexGrow(1)
          }
          .padding({ left: 20, right: 20, top: 18, bottom: 18 })
          .backgroundColor(Color.White)
          .borderRadius(22)
          .margin({ bottom: 14 })
        }, (_: Product, index: number) => `${index}`)
      }
      .padding({ left: 24, right: 24 })
    }
  }

  @Builder
  private buildEmptyState(text: string): void {
    Column() {
      Text(text)
        .fontColor('#999999')
        .fontSize(14)
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding({ top: 20, bottom: 20 })
    }
  }

  build() {
    Column() {
      Scroll(this.scroller) {
        Column() {
          this.buildHero();
          this.buildStatHighlights();
          this.buildCategoryStrip();
          this.buildSectionHeader('主编推荐', '前往书库', () => this.toLibrary());
          this.buildProductGrid(this.featured);
          this.buildSectionHeader('正在热读', '查看全部', () => this.toLibrary());
          this.buildTrendingList();
          this.buildSectionHeader('活动推荐', '更多活动', () => this.toLibrary());
          this.buildAds();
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
    .backgroundColor('#F5F6FA')
  }
}
