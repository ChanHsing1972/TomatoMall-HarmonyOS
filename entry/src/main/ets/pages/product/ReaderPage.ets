import { ChapterItem } from '../../model/Chapter';
import { ReaderService } from '../../service/ReaderService';
import { showToast } from '../../common/utils/Toast';
import { NavigationStore } from '../../common/navigation/NavigationStore';

@Component
export struct ReaderPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @State chapters: ChapterItem[] = [];
  @State currentChapter?: ChapterItem = undefined;
  @State loading: boolean = true;
  private productId: string = '';
  private initialChapterId: string = '';

  aboutToAppear(): void {
    this.productId = NavigationStore.readerProductId;
    this.initialChapterId = NavigationStore.readerChapterId;
    if (!this.productId) {
      showToast('未选择图书');
      this.loading = false;
      return;
    }
    this.loadChapters();
  }

  private async loadChapters() {
    this.loading = true;
    try {
      this.chapters = await ReaderService.chapters(this.productId);
      const initial = this.initialChapterId
        ? Number(this.initialChapterId)
        : (this.chapters.length > 0 ? this.chapters[0].chapterId : undefined);
      if (initial !== undefined) {
        await this.loadChapter(initial);
      }
    } catch (err) {
      console.error('load chapter list failed', err);
      showToast('获取章节失败');
    } finally {
      this.loading = false;
    }
  }

  private async loadChapter(chapterId: number) {
    try {
      this.currentChapter = await ReaderService.chapter(this.productId, chapterId.toString());
    } catch (err) {
      console.error('load chapter failed', err);
      showToast('无法加载章节');
    }
  }

  private goChapter(chapterNo?: number) {
    if (!chapterNo) {
      showToast('没有更多章节');
      return;
    }
    const match = this.chapters.find((item) => item.chapterNo === chapterNo);
    if (!match) {
      showToast('章节未找到');
      return;
    }
    this.loadChapter(match.chapterId);
  }

  @Builder
  private PageHeader(): void {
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

      Text('阅读')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .textAlign(TextAlign.Center)
        .width('100%')
        .alignSelf(ItemAlign.Center)
    }
    .height(56)
    .width('100%')
    .backgroundColor(Color.White)
    .shadow({ radius: 2, color: 'rgba(0,0,0,0.05)', offsetY: 1 })
    .zIndex(1)
  }

  build() {
    Column() {
      this.PageHeader()
      if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 120 })
      } else if (!this.currentChapter) {
        Text('暂无可阅读的内容')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ top: 120 })
      } else {
        Column() {
          Text(this.currentChapter.chapterTitle)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 24, bottom: 12 })
            .padding({ left: 24, right: 24 })
          Scroll() {
            Column() {
              Text(this.currentChapter.chapterContent ?? '暂无正文')
                .fontSize(16)
                .lineHeight(28)
                .fontColor('#333333')
                .textAlign(TextAlign.JUSTIFY)
                .padding({ left: 24, right: 24, bottom: 40 })
            }
          }
          .layoutWeight(1)
          Row() {
            Button('上一章')
              .height(44)
              .width('40%')
              .backgroundColor('#F0F0F0')
              .fontColor('#111111')
              .borderRadius(14)
              .onClick(() => this.goChapter(this.currentChapter?.prevChapterNo))
            Button('下一章')
              .height(44)
              .width('40%')
              .backgroundColor('#111111')
              .fontColor(Color.White)
              .borderRadius(14)
              .margin({ left: 16 })
              .onClick(() => this.goChapter(this.currentChapter?.nextChapterNo))
          }
          .padding({ left: 24, right: 24, top: 12, bottom: 24 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
  }
}
