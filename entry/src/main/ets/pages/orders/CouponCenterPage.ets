import { CouponItem } from '../../model/Coupon';
import { CouponService } from '../../service/CouponService';
import { SessionManager } from '../../common/storage/SessionManager';
import { showToast } from '../../common/utils/Toast';

@Component
export struct CouponCenterPage {
  @State activeList: CouponItem[] = [];
  @State userList: CouponItem[] = [];
  @State loading: boolean = true;

  aboutToAppear(): void {
    this.loadData();
  }

  private async loadData() {
    this.loading = true;
    try {
      this.activeList = await CouponService.listActive();
      if (SessionManager.hasLogin()) {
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

  private async claim(couponId?: number) {
    if (!couponId) {
      return;
    }
    if (!SessionManager.hasLogin()) {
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
        Text(`门槛 ${item.threshold ?? '0'} 元`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
        Text(`截止 ${item.expireTime ?? '--'}`)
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
        .onClick(() => action && action())
    }
    .padding({ left: 20, right: 20, top: 20, bottom: 20 })
    .backgroundColor(Color.White)
    .borderRadius(20)
    .margin({ bottom: 16 })
  }

  build() {
    Column() {
      if (this.loading) {
        LoadingProgress()
          .width(48)
          .height(48)
          .margin({ top: 120 })
      } else {
        Scroll() {
          Column() {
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
                this.CouponCard(item, () => {
                  this.claim(item.id);
                });
              }, (item: CouponItem, index: number) => `${item.id ?? index}`)
            }

            Text('我的优惠券')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 24, bottom: 12 })
            if (!SessionManager.hasLogin()) {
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
              }, (item: CouponItem, index: number) => `mine-${item.id ?? index}`)
            }
          }
          .padding({ left: 16, right: 16, bottom: 40 })
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6FA')
  }
}
