import { CouponItem } from '../../model/Coupon';
import { CouponService } from '../../service/CouponService';
import { SessionManager, TOKEN_KEY } from '../../common/storage/SessionManager';
import { showToast } from '../../common/utils/Toast';
import { formatDate, formatPrice } from '../../common/utils/Formatter';

@Component
export struct CouponCenterPage {
  @Consume('rootNav') rootNav: NavPathStack;
  @StorageLink(TOKEN_KEY) @Watch('handleTokenChange') tokenSnapshot: string = '';
  @State activeList: CouponItem[] = [];
  @State userList: CouponItem[] = [];
  @State loading: boolean = true;

  aboutToAppear(): void {
    this.loadData();
  }

  private handleTokenChange(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    this.loading = true;
    try {
      this.activeList = await CouponService.listActive();
      if (this.isLoggedIn()) {
        this.userList = await CouponService.listUser();
      } else {
        this.userList = [];
      }
    } catch (err) {
      console.error('load coupons failed', err);
      showToast('获取优惠券失败');
    } finally {
      this.loading = false;
    }
  }

  private async claim(couponId?: string): Promise<void> {
    if (!couponId) {
      return;
    }
    if (!this.isLoggedIn()) {
      showToast('请先登录');
      return;
    }
    try {
      await CouponService.claim(couponId);
      showToast('领取成功');
      await this.loadData();
    } catch (err) {
      console.error('claim coupon failed', err);
      showToast('领取失败');
    }
  }

  private isLoggedIn(): boolean {
    return this.tokenSnapshot !== undefined && this.tokenSnapshot.length > 0;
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

      Text('优惠券中心')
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

  @Builder
  private renderActiveCoupons(): void {
    Text('可领取的优惠券')
      .fontSize(20)
      .fontWeight(FontWeight.Bold)
      .margin({ top: 24, bottom: 12 })
    if (this.activeList.length === 0) {
      Text('暂无活动')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 16 })
    } else {
      ForEach(this.activeList, (item: CouponItem, index: number) => {
        this.CouponCard(item, () => this.claim(item.id));
      }, (_: CouponItem, index: number) => `${index}`)
    }
  }

  @Builder
  private renderUserCoupons(): void {
    Text('我的优惠券')
      .fontSize(20)
      .fontWeight(FontWeight.Bold)
      .margin({ top: 24, bottom: 12 })
    if (!this.isLoggedIn()) {
      Text('登录后查看')
        .fontSize(14)
        .fontColor('#666666')
    } else if (this.userList.length === 0) {
      Text('暂无已领优惠券')
        .fontSize(14)
        .fontColor('#666666')
    } else {
      ForEach(this.userList, (item: CouponItem, index: number) => {
        this.CouponCard(item, undefined, item.status ?? '已领取');
      }, (_: CouponItem, index: number) => `mine-${index}`)
    }
  }

  @Builder
  private renderBody(): void {
    if (this.loading) {
      Column() {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 120 })
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .layoutWeight(1)
    } else {
      List() {
        ListItem() {
          Text('可领取的优惠券')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 24, bottom: 12 })
        }

        if (this.activeList.length === 0) {
          ListItem() {
            Text('暂无活动')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 16 })
          }
        } else {
          ForEach(this.activeList, (item: CouponItem, index: number) => {
            ListItem() {
              this.CouponCard(item, () => this.claim(item.id));
            }
          }, (_: CouponItem, index: number) => `${index}`)
        }

        ListItem() {
          Text('我的优惠券')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 24, bottom: 12 })
        }

        if (!this.isLoggedIn()) {
          ListItem() {
            Text('登录后查看')
              .fontSize(14)
              .fontColor('#666666')
          }
        } else if (this.userList.length === 0) {
          ListItem() {
            Text('暂无已领优惠券')
              .fontSize(14)
              .fontColor('#666666')
          }
        } else {
          ForEach(this.userList, (item: CouponItem, index: number) => {
            ListItem() {
              this.CouponCard(item, undefined, item.status ?? '已领取');
            }
          }, (_: CouponItem, index: number) => `mine-${index}`)
        }
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16, bottom: 40 })
      .scrollBar(BarState.Off)
    }
  }

  @Builder
  private CouponCard(item: CouponItem, action?: () => void, actionText: string = '领取'): void {
    Row() {
      // Left Side: Value
      Column() {
        Row() {
          Text('¥')
            .fontSize(14)
            .fontColor('#FF3B30')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 4 })
          Text(`${item.value}`)
            .fontSize(32)
            .fontColor('#FF3B30')
            .fontWeight(FontWeight.Bold)
        }
        .alignItems(VerticalAlign.Bottom)
        
        Text(item.minimumSpend ? `满${item.minimumSpend}可用` : '无门槛')
          .fontSize(11)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .width(100)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .border({ width: { right: 1 }, color: '#F5F5F5', style: BorderStyle.Dashed })

      // Right Side: Info
      Column() {
        Row() {
          Text('优惠券')
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor('#FF3B30')
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .borderRadius(4)
            .margin({ right: 6 })
          
          Text(item.name ?? '优惠券')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')

        Text(item.description ?? '全场通用')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 8 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`有效期至 ${formatDate(item.endDate) || '长期有效'}`)
            .fontSize(11)
            .fontColor('#999999')
            .layoutWeight(1)
          
          Button(actionText)
            .height(28)
            .fontSize(12)
            .backgroundColor(action ? '#111111' : '#F5F5F5')
            .fontColor(action ? Color.White : '#999999')
            .borderRadius(14)
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              if (action) {
                action();
              }
            })
        }
        .width('100%')
        .margin({ top: 12 })
        .alignItems(VerticalAlign.Center)
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ bottom: 12, left: 16, right: 16 })
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.04)', offsetY: 2 })
  }

  build() {
    NavDestination() {
      Column() {
        this.PageHeader();
        this.renderBody();
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
