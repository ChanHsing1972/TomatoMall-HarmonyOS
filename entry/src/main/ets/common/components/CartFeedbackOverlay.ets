@Component
export struct CartFeedbackOverlay {
  // Feedback overlay component
  @Prop visible: boolean = false;
  @Prop message: string = '已加入购物袋';
  @Prop detail: string = '可在购物袋中查看与结算';
  @Prop primaryLabel: string = '查看购物袋';
  @Link primaryActionToken: number;

  build() {
    Column() {
      Blank().layoutWeight(1)
      if (this.visible) {
        Row() {
          Column() {
            Row() {
              Text('✓')
                .fontSize(16)
                .fontColor('#111111')
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .width(32)
                .height(32)
                .textAlign(TextAlign.Center)
                .fontWeight(FontWeight.Bold)
              Column() {
                Text(this.message)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Color.White)
                Text(this.detail)
                  .fontSize(12)
                  .fontColor('#D1D1D6')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
            }
            .width('100%')
            
            Button(this.primaryLabel)
              .height(36)
              .backgroundColor(Color.White)
              .fontColor('#111111')
              .borderRadius(18)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .margin({ top: 16 })
              .width('100%')
              .onClick(() => this.primaryActionToken += 1)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 20, bottom: 20 })
        }
        .width('100%')
        .backgroundColor('rgba(17,17,17,0.95)')
        .borderRadius(24)
        .margin({ left: 24, right: 24, bottom: 48 })
        .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)', offsetY: 10 })
      }
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(this.visible ? HitTestMode.Default : HitTestMode.Transparent)
  }
}
