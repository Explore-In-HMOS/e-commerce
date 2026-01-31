import { AppConstants, RawProduct, getRawProductImage } from 'commons_lib';

@Component
export struct FlashSaleBanner {
  build() {
    Row() {
      Column() {
        Row() {
          Text('Flash Sale')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD700')
          Text(' - Up to 50% OFF')
            .fontSize(12)
            .fontColor(Color.White)
        }
        Text('Ends in 02:45:30')
          .fontSize(10)
          .fontColor('#CCCCCC')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Image($r('app.media.icon_flash'))
        .width(20)
        .height(20)
        .fillColor(Color.White)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#1A1A2E')
    .borderRadius(12)
    .margin({ left: 12, right: 12, top: 12 })
  }
}

@Component
export struct FreeShippingBanner {
  build() {
    Row() {
      Image($r('app.media.icon_truck'))
        .width(16)
        .height(16)
        .fillColor(Color.White)
        .margin({ right: 8 })

      Text('Free Shipping on orders over $20')
        .fontSize(12)
        .fontColor(Color.White)
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#108c04')
    .borderRadius(8)
    .margin({ left: 12, right: 12, top: 8 })
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct SectionHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';

  build() {
    Row() {
      Column() {
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)
        Text(this.subtitle)
          .fontSize(11)
          .fontColor(AppConstants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('See All')
        .fontSize(12)
        .fontColor(AppConstants.PRIMARY_COLOR)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 16, bottom: 8 })
  }
}

@Component
export struct ProductHorizontalList {
  @Prop products: RawProduct[] = [];
  getStockLabel: (product: RawProduct) => string = () => '';
  onSelectProduct: (product: RawProduct) => void = () => {};

  build() {
    List({ space: 12 }) {
      ForEach(this.products, (product: RawProduct) => {
        ListItem() {
          ProductCardSmall({
            product: product,
            stockLabel: this.getStockLabel(product),
            onSelect: () => {
              this.onSelectProduct(product);
            }
          })
        }
      })
    }
    .listDirection(Axis.Horizontal)
    .scrollBar(BarState.Off)
    .padding({ left: 12, right: 12 })
    .height(160)
  }
}

@Component
export struct ProductCardSmall {
  @Prop product: RawProduct;
  @Prop stockLabel: string = '';
  onSelect: () => void = () => {};

  build() {
    Column() {
      Stack() {
        Image(getRawProductImage(this.product))
          .width('100%')
          .height(80)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        if (this.product.discountRate > 0) {
          Text(`-${this.product.discountRate}%`)
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(4)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .position({ x: 4, y: 4 })
        }

        if (this.stockLabel.length > 0) {
          Text(this.stockLabel)
            .fontSize(8)
            .fontColor(Color.White)
            .backgroundColor('#FF6B00')
            .borderRadius(4)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .position({ x: 4, y: 58 })
        }
      }
      .width(100)
      .height(80)

      Text(this.product.title)
        .fontSize(11)
        .fontColor(AppConstants.TEXT_PRIMARY)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 6 })
        .width(100)

      Row() {
        Text(`$${this.product.price.toFixed(2)}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)

        if (this.product.rrp > 0 && this.product.rrp > this.product.price) {
          Text(`$${this.product.rrp.toFixed(2)}`)
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .decoration({ type: TextDecorationType.LineThrough })
            .margin({ left: 4 })
        }
      }
      .margin({ top: 4 })

      Row() {
        Text(this.product.starScore.toString())
          .fontSize(10)
          .fontColor('#FFB800')
        Text(` (${this.product.voteCount})`)
          .fontSize(9)
          .fontColor(AppConstants.TEXT_SECONDARY)
      }
      .margin({ top: 2 })
    }
    .width(110)
    .padding(6)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .onClick(() => {
      this.onSelect();
    })
  }
}

@Component
export struct ProductGrid {
  @Prop products: RawProduct[] = [];
  getStockLabel: (product: RawProduct) => string = () => '';
  onSelectProduct: (product: RawProduct) => void = () => {};
  onAddToCart: (product: RawProduct) => void = () => {};

  build() {
    Column() {
      ForEach(this.products, (product: RawProduct) => {
        ProductCardLarge({
          product: product,
          stockLabel: this.getStockLabel(product),
          onSelect: () => {
            this.onSelectProduct(product);
          },
          onAddToCart: () => {
            this.onAddToCart(product);
          }
        })
      })
    }
    .padding({ left: 12, right: 12 })
  }
}

@Component
export struct ProductCardLarge {
  @Prop product: RawProduct;
  @Prop stockLabel: string = '';
  onSelect: () => void = () => {};
  onAddToCart: () => void = () => {};

  build() {
    Row() {
      Stack() {
        Image(getRawProductImage(this.product))
          .width(70)
          .height(70)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        if (this.product.discountRate > 0) {
          Text(`-${this.product.discountRate}%`)
            .fontSize(9)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 2, y: 2 })
        }

        if (this.stockLabel.length > 0) {
          Text(this.stockLabel)
            .fontSize(7)
            .fontColor(Color.White)
            .backgroundColor('#FF6B00')
            .borderRadius(4)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .position({ x: 2, y: 52 })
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
              .fontSize(11)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 6 })
          }
        }
        .margin({ top: 6 })

        Row() {
          Row() {
            Text(this.product.starScore.toString())
              .fontSize(10)
              .fontColor('#FFB800')
            Text(` (${this.product.voteCount})`)
              .fontSize(9)
              .fontColor(AppConstants.TEXT_SECONDARY)
          }

          Text(`${this.product.soldCount} sold`)
            .fontSize(9)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ left: 8 })

          Text(this.stockLabel || 'In Stock')
            .fontSize(8)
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
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width(32)
      .height(32)
      .backgroundColor(AppConstants.PRIMARY_COLOR)
      .borderRadius(16)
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
      this.onSelect();
    })
  }
}

@Component
export struct WearableHeader {
  @Prop title: string = '';
  onBack: () => void = () => {};

  build() {
    Row() {
      Blank().height('100%').width('20%')
      Button() {
        Text('<')
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width(36)
      .height(36)
      .backgroundColor('#1A1A2E')
      .borderRadius(18)
      .onClick(() => {
        this.onBack();
      })

      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .layoutWeight(0.3)
        .textAlign(TextAlign.Start)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ left: '9vp' })

      Column().width(16)
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .height(48)
    .padding({ left: 8, right: 8 })
  }
}
