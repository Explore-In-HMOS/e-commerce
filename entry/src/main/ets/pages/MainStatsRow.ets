@Component
export struct MainStatsRow {
  @Prop productCount: number = 0;
  @Prop cartCount: number = 0;

  build() {
    Row() {
      Column() {
        Text(this.productCount.toString())
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(Color.White)
        Text('Products').fontSize(10).fontColor('#888888')
      }

      Divider().vertical(true).height(30).color('#333333').margin({ left: 20, right: 20 })

      Column() {
        Text(this.cartCount.toString())
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#4ECDC4')
        Text('In Cart').fontSize(10).fontColor('#888888')
      }
    }
    .width('100%')
    .padding(12)
    .margin({ top: 8 })
    .justifyContent(FlexAlign.Center)
  }
}
