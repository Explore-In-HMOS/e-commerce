import { AppConstants, RawProduct, getRawProductImage } from 'commons_lib';

@Component
export struct SearchProductListItem {
  @Prop product: RawProduct;
  @Prop stockLabel: string = '';
  onAddToCart: () => void = () => {};
  onSelectProduct: () => void = () => {};

  build() {
    Row() {
      Stack() {
        Image(getRawProductImage(this.product))
          .width(60)
          .height(60)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        if (this.product.discountRate > 0) {
          Text(`-${this.product.discountRate}%`)
            .fontSize(8)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(4)
            .padding({ left: 2, right: 2, top: 1, bottom: 1 })
            .position({ x: 2, y: 2 })
        }

        if (this.stockLabel.length > 0) {
          Text(this.stockLabel)
            .fontSize(8)
            .fontColor(Color.White)
            .backgroundColor('#FF6B00')
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 2, y: 44 })
        }
      }

      Column() {
        Text(this.product.title)
          .fontSize(12)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$${this.product.price.toFixed(2)}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.PRIMARY_COLOR)

          if (this.product.rrp > 0 && this.product.rrp > this.product.price) {
            Text(`$${this.product.rrp.toFixed(2)}`)
              .fontSize(10)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 6 })
          }
        }
        .margin({ top: 4 })

        Row() {
          Text(this.product.starScore.toString())
            .fontSize(10)
            .fontColor('#FFB800')
          Text(` | ${this.product.soldCount} sold`)
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)

          Text(this.stockLabel || 'In Stock')
            .fontSize(9)
            .fontColor(this.stockLabel.length > 0 ? '#FF6B00' : AppConstants.SUCCESS_COLOR)
            .margin({ left: 8 })

          if (this.product.hasFreeShipping) {
            Text('Free Ship')
              .fontSize(8)
              .fontColor(AppConstants.SUCCESS_COLOR)
              .backgroundColor('#E8F5E9')
              .borderRadius(4)
              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
              .margin({ left: 8 })
          }
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      Button() {
        Text('+')
          .fontSize(16)
          .fontColor(Color.White)
      }
      .width(28)
      .height(28)
      .backgroundColor(AppConstants.PRIMARY_COLOR)
      .borderRadius(14)
      .onClick(() => {
        this.onAddToCart();
      })
    }
    .width('100%')
    .padding(10)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onSelectProduct();
    })
  }
}
