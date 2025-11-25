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
  private renderHeader(): void {
    Row() {
      Button('返回')
        .height(34)
        .width(82)
        .backgroundColor('#F0F0F2')
        .fontColor('#111111')
        .borderRadius(16)
        .onClick(() => this.rootNav.pop())
      Text('优惠券中心')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .margin({ left: 12 })
    }
    .padding({ left: 24, right: 24, top: 20, bottom: 10 })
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
      Column() {
        Text(item.name ?? '优惠券')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Text(item.description ?? '')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 6 })
        Text(`面值 ${formatPrice(item.value, '¥ ')}`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
        Text(`门槛 满 ${formatPrice(item.minimumSpend ?? 0, '¥ ')}`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 2 })
        Text(`截止 ${formatDate(item.endDate) || '--'}`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 2 })
      }
      .flexGrow(1)
      Button(actionText)
        .height(40)
        .width(100)
        .backgroundColor('#111111')
        .fontColor(Color.White)
        .borderRadius(12)
        .onClick(() => {
          if (action) {
            action();
          }
        })
    }
    .padding({ left: 20, right: 20, top: 20, bottom: 20 })
    .backgroundColor(Color.White)
    .borderRadius(20)
    .margin({ bottom: 16 })
  }

  build() {
    NavDestination() {
      Column() {
        this.renderHeader();
        this.renderBody();
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6FA')
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
  }
}
