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
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 8 })
      Text('发现下一本心头好 · 今日推荐已更新')
        .fontSize(14)
        .fontColor('rgba(255,255,255,0.7)')
        .margin({ top: 6 })
      TextInput({ placeholder: '输入书名 / 作者 / 关键词' })
        .height(44)
        .backgroundColor(Color.White)
        .borderRadius(14)
        .padding({ left: 16, right: 16 })
        .margin({ top: 18 })
        .onChange((value: string) => {
          this.sharedKeyword = value;
        })
        .onSubmit(() => this.search())
      Row() {
        Button('搜索书库')
          .height(44)
          .borderRadius(14)
          .backgroundColor('#FF5C00')
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.search())
        Button('热榜速览')
          .height(44)
          .borderRadius(14)
          .margin({ left: 12 })
          .backgroundColor('rgba(255,255,255,0.15)')
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.toLibrary())
      }
      .margin({ top: 16 })
    }
    .padding({ left: 24, right: 24, top: 32, bottom: 32 })
    .backgroundColor('#11131A')
    .borderRadius({ bottomLeft: 28, bottomRight: 28 })
  }

  @Builder
  private buildStatHighlights(): void {
    Row() {
      this.buildStatCard('上新', `${this.featured.length} 本`, '#FDF1E8', '#FF8A3C');
      this.buildStatCard('精选', `${this.products.length} 本`, '#EBF6FF', '#2E7DFF');
      this.buildStatCard('热读', `${this.trending.length} 本`, '#F1EDFF', '#6A4DFF');
    }
    .padding({ left: 24, right: 24, top: 20 })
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
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .backgroundColor('#F3F4F6')
            .borderRadius(18)
            .fontColor('#333333')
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
                .height(190)
                .borderRadius(20)
                .objectFit(ImageFit.Cover)
              Text(item.title ?? '')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ top: 10 })
              Text(item.content ?? '')
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 4 })
            }
            .padding({ left: 18, right: 18, top: 16, bottom: 16 })
            .backgroundColor(Color.White)
            .borderRadius(24)
            .onClick(() => this.openBook(item.productId))
          }, (_: Advertisement, index: number) => `${index}`)
        }
        .autoPlay(true)
        .loop(true)
        .indicator(true)
        .margin({ top: 8 })
        .height(260)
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
              .height(140)
              .borderRadius(18)
              .objectFit(ImageFit.Cover)
            Text(item.title ?? '')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 8 })
            Text(formatPrice(item.price ?? '0'))
              .fontSize(14)
              .fontColor('#FF5C00')
              .margin({ top: 2 })
            Button('查看详情')
              .height(34)
              .margin({ top: 8 })
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .onClick(() => this.openBook(item.id))
          }
          .padding({ left: 14, right: 14, top: 14, bottom: 14 })
          .backgroundColor(Color.White)
          .borderRadius(20)
          .width('48%')
          .margin({ bottom: 16 })
        }, (_: Product, index: number) => `${index}`)
      }
      .padding({ left: 24, right: 24, top: 8 })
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
              .fontColor('#FF5C00')
              .margin({ right: 12 })
            Image(item.cover ?? '')
              .width(72)
              .height(96)
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
              .margin({ right: 16 })
            Column() {
              Text(item.title ?? '')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(item.description ?? '')
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(2)
                .margin({ top: 4 })
              Row() {
                Text(formatPrice(item.price ?? '0'))
                  .fontSize(14)
                  .fontColor('#111111')
                Button('详情')
                  .height(32)
                  .margin({ left: 12 })
                  .backgroundColor('#F2F2F2')
                  .fontColor('#111111')
                  .onClick(() => this.openBook(item.id))
              }
              .margin({ top: 8 })
            }
            .flexGrow(1)
          }
          .padding({ left: 18, right: 18, top: 16, bottom: 16 })
          .backgroundColor(Color.White)
          .borderRadius(20)
          .margin({ bottom: 12 })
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
