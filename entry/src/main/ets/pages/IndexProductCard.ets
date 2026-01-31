import { AppConstants, Cart, Product } from 'commons_lib';

@Component
export struct IndexProductCard {
  @ObjectLink product: Product;
  @Link cart: Cart;

  build() {
    Row() {
      Image(this.product.image).width(50).height(50).borderRadius(8).objectFit(ImageFit.Cover)

      Column() {
        Text(this.product.name)
          .fontSize(12).fontColor(AppConstants.TEXT_PRIMARY)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$${this.product.price.toFixed(2)}`)
            .fontSize(14).fontWeight(FontWeight.Bold).fontColor(AppConstants.PRIMARY_COLOR)
          if (this.product.getDiscountPercentage() > 0) {
            Text(`-${this.product.getDiscountPercentage()}%`)
              .fontSize(10).fontColor(AppConstants.SUCCESS_COLOR).margin({ left: 4 })
          }
        }

        Text(this.product.soldCount).fontSize(10).fontColor(AppConstants.TEXT_SECONDARY)
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 8 })

      Button() {
        Text('+').fontSize(16).fontColor(Color.White)
      }
      .width(30).height(30).backgroundColor(AppConstants.PRIMARY_COLOR).borderRadius(15)
      .onClick(() => { this.cart.addItem(this.product); })
    }
    .width('100%').padding(8).backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12).margin({ bottom: 8 })
  }
}
