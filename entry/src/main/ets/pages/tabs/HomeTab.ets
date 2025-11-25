import { Advertisement } from '../../model/Ad';
import { Product } from '../../model/Product';
import { AdService } from '../../service/AdService';
import { ProductService } from '../../service/ProductService';
import { showToast } from '../../common/utils/Toast';
import { formatPrice } from '../../common/utils/Formatter';
import { SEARCH_KEY, ACTIVE_TAB_KEY } from '../../common/storage/StorageKeys';
import { NavigationStore } from '../../common/navigation/NavigationStore';
import { normalizeAssetUrl } from '../../common/utils/Url';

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
      Text('TomatoMall')
        .fontSize(34)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .alignSelf(ItemAlign.Start)
      
      Text('发现下一本心头好')
        .fontSize(14)
        .fontColor('#666666')
        .alignSelf(ItemAlign.Start)
        .margin({ top: 4 })
    }
    .padding({ left: 20, right: 20, top: 20, bottom: 10 })
    .width('100%')
  }

  @Builder
  private buildAds(): void {
    if (this.ads.length > 0) {
      Column() {
        Swiper() {
          ForEach(this.ads, (item: Advertisement, index: number) => {
            Image(normalizeAssetUrl(item.imgUrl) ?? '')
              .width('100%')
              .height(200)
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
              .onClick(() => this.openBook(item.productId))
          }, (_: Advertisement, index: number) => `${index}`)
        }
        .autoPlay(true)
        .loop(true)
        .indicator(true)
        .height(200)
        .width('100%')
        .borderRadius(12)
      }
      .padding({ left: 20, right: 20, top: 10, bottom: 20 })
    }
  }

  @Builder
  private buildSectionHeader(title: string, actionText: string, action: () => void): void {
    Row() {
      Text(title)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      Blank()
        .layoutWeight(1)
      Text(actionText)
        .fontSize(14)
        .fontColor('#0A84FF') // Apple Blue
        .onClick(action)
    }
    .padding({ left: 20, right: 20, top: 20, bottom: 10 })
    .alignItems(VerticalAlign.Center)
    .width('100%')
  }

  @Builder
  private buildProductGrid(items: Product[]): void {
    if (items.length === 0) {
      this.buildEmptyState('暂无精选书籍');
    } else {
      Grid() {
        ForEach(items, (item: Product, index: number) => {
          GridItem() {
            Column() {
              Image(normalizeAssetUrl(item.cover) ?? '')
                .width('100%')
                .height(180)
                .borderRadius(8)
                .objectFit(ImageFit.Cover)
              
              Text(item.title ?? '')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#111111')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 8 })
                .height(40)
                
              Text(item.author ?? '未知作者')
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(1)
                .margin({ top: 4 })

              Text(formatPrice(item.price ?? '0'))
                .fontSize(14)
                .fontColor('#0A84FF')
                .fontWeight(FontWeight.Medium)
                .margin({ top: 4 })
            }
            .padding(10)
            .backgroundColor(Color.White) // 白色卡片
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
            .onClick(() => this.openBook(item.id))
          }
        }, (_: Product, index: number) => `${index}`)
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .padding({ left: 20, right: 20 })
      .height(items.length > 2 ? (Math.ceil(items.length / 2) * 280) : 280) 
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
            Image(normalizeAssetUrl(item.cover) ?? '')
              .width(60)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
              .margin({ right: 16 })
              
            Column() {
              Text(item.title ?? '')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#111111')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                
              Text(item.description ?? '')
                .fontSize(13)
                .fontColor('#666666')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 4 })
                .width('100%')
              
              Blank()
              
              Row() {
                 Text(formatPrice(item.price ?? '0'))
                  .fontSize(14)
                  .fontColor('#0A84FF')
              }
            }
            .alignItems(HorizontalAlign.Start)
            .height(80)
            .layoutWeight(1)
          }
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 12 })
          .onClick(() => this.openBook(item.id))
        }, (_: Product, index: number) => `${index}`)
      }
      .padding({ left: 20, right: 20 })
    }
  }

  @Builder
  private buildEmptyState(text: string): void {
    Column() {
      Text(text)
        .fontColor('#8E8E93')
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
          this.buildAds();
          
          this.buildSectionHeader('正在热读', '查看全部', () => this.toLibrary());
          this.buildTrendingList();
          
          if (this.loading) {
            LoadingProgress()
              .width(40)
              .height(40)
              .color('#111111')
              .margin({ top: 32, bottom: 32 })
          }
          
          Blank().height(100)
        }
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}
