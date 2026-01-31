import { AppConstants, Cart, getRawProductImage, mapRawProductToProduct, RawProduct } from 'commons_lib';

@Component
export struct VoiceSearchResultItem {
  @ObjectLink product: RawProduct;
  @Consume cart: Cart;
  @Consume selectedProduct: RawProduct | null;
  @Consume('pageInfos') pageInfos: NavPathStack;
  onAddToCart: () => void = () => {};

  build() {
    Row() {
      Image(getRawProductImage(this.product))
        .width(50)
        .height(50)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)

      Column() {
        Text(this.product.title)
          .fontSize(12)
          .fontColor(Color.White)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$` + this.product.price.toFixed(2))
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.PRIMARY_COLOR)

          if (this.product.discountRate > 0) {
            Text(`-` + this.product.discountRate.toString() + `%`)
              .fontSize(10)
              .fontColor('#E74C3C')
              .margin({ left: 6 })
          }
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })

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
        this.cart.addItem(mapRawProductToProduct(this.product));
        this.onAddToCart();
      })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.selectedProduct = this.product;
      this.pageInfos.pushPathByName('ProductDetail', null);
    })
  }
}
