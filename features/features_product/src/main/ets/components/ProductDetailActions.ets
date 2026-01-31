import { AppConstants } from 'commons_lib';

@Component
export struct ProductDetailActions {
  @Link quantity: number;
  @Prop price: number = 0;
  onAddToCart: () => void = () => {};
  onView3D: () => void = () => {};

  build() {
    Column() {
      this.quantityRow();
      this.actionButtons();
    }
    .width('90%')
  }

  @Builder
  quantityRow() {
    Row() {
      Text('Quantity')
        .fontSize(14)
        .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)

      Blank().width('25%')

      Row() {
        Button('-')
          .width(32)
          .height(32)
          .fontSize(18)
          .backgroundColor(AppConstants.DETAIL_CARD)
          .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
          .borderRadius(16)
          .border({ width: 1, color: AppConstants.DETAIL_CARD_BORDER })
          .onClick(() => { if (this.quantity > 1) {this.quantity--;} })
        
        Text(this.quantity.toString())
          .fontSize(16)
          .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
          .margin({ left: 16, right: 16 })
          .width(32)
          .textAlign(TextAlign.Center)

        Button('+')
          .width(32)
          .height(32)
          .fontSize(18)
          .backgroundColor(AppConstants.DETAIL_ACCENT_ORANGE)
          .fontColor(AppConstants.DETAIL_DISCOUNT_TEXT)
          .borderRadius(16)
          .onClick(() => { this.quantity++; })
      }.width('40%')
    }
    .width('100%')
    .margin({ bottom: 16 })
  }

  @Builder
  actionButtons() {
    Column() {
      Row() {
        Column() {
          Text('Total').fontSize(11).fontColor(AppConstants.DETAIL_TEXT_SECONDARY)
          Blank().width('100%').height('15%')
          Text('$' + (this.price * this.quantity).toFixed(2))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
        }.alignItems(HorizontalAlign.Start)
        Blank()
      }
      .width('100%')
      .margin({ bottom: 12 })

      Button('Add to Cart')
        .width('100%')
        .height(36)
        .backgroundColor(AppConstants.DETAIL_ACCENT_ORANGE)
        .fontColor(AppConstants.DETAIL_DISCOUNT_TEXT)
        .fontWeight(FontWeight.Bold)
        .onClick(() => { this.onAddToCart(); })

      Button('View in 3D')
        .width('100%')
        .height(36)
        .margin({ top: 10 })
        .backgroundColor(AppConstants.DETAIL_ACCENT_BLUE)
        .fontColor(AppConstants.DETAIL_TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .onClick(() => { this.onView3D(); })
    }
    .width('100%')
    .margin({ bottom: 20 })
  }
}
