@Component
export struct CartFeedbackOverlay {
  @Prop visible: boolean = false;
  @Prop message: string = '已加入购物袋';
  @Prop detail: string = '可在购物袋中查看与结算';
  @Prop primaryLabel: string = '查看购物袋';
  @Prop onPrimary: () => void = () => {};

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
              .margin({ left: 12 })
            }
            Button(this.primaryLabel)
              .height(38)
              .width(160)
              .margin({ top: 16 })
              .fontColor('#111111')
              .borderRadius(16)
              .onClick(() => this.onPrimary())
          }
          .padding({ left: 20, right: 20, top: 20, bottom: 20 })
        }
        .backgroundColor('rgba(0,0,0,0.92)')
        .borderRadius(28)
        .margin({ left: 24, right: 24, bottom: 48 })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
    .alignItems(HorizontalAlign.Center)
  }
}
