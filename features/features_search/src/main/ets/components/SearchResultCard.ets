import { AppConstants, RawProduct, getRawProductImage } from 'commons_lib';

@Component
export struct SearchResultCard {
  @Prop product: RawProduct;
  onAddToCart: () => void = () => {};
  onProductClick: () => void = () => {};

  build() {
    Row() {
      // Product Image
      Stack() {
        Image(getRawProductImage(this.product))
          .width(70)
          .height(70)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)

        if (this.product.discountRate > 0) {
          Text(`-${this.product.discountRate}%`)
            .fontSize(9)
            .fontColor(Color.White)
            .backgroundColor(AppConstants.ERROR_COLOR)
            .borderRadius(4)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .position({ x: 4, y: 4 })
        }
      }

      // Product Info
      Column() {
        Text(this.product.title)
          .fontSize(13)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(`$` + this.product.price.toFixed(2))
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.SUCCESS_COLOR)

          if (this.product.rrp > 0 && this.product.rrp > this.product.price) {
            Text(`$` + this.product.rrp.toFixed(2))
              .fontSize(11)
              .fontColor(AppConstants.TEXT_SECONDARY)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 6 })
          }
        }
        .margin({ top: 6 })

        // Rating row
        Row() {
          this.ratingStars(this.product.starScore);

          Text(` (${this.product.voteCount})`)
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)
            .margin({ left: 4 })
        }
        .margin({ top: 4 })

        // Additional info
        Row() {
          Text(`${this.product.soldCount} sold`)
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)

          if (this.product.hasFreeShipping) {
            Text('Free Ship')
              .fontSize(9)
              .fontColor(AppConstants.SUCCESS_COLOR)
              .backgroundColor('#E8F5E9')
              .borderRadius(4)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .margin({ left: 8 })
          }
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })

      // Add to cart button
      Button() {
        Text('+')
          .fontSize(18)
          .fontColor(Color.White)
      }
      .width(36)
      .height(36)
      .backgroundColor(AppConstants.PRIMARY_COLOR)
      .borderRadius(18)
      .onClick(() => {
        this.onAddToCart();
      })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(14)
    .border({ width: 1, color: AppConstants.SURFACE_COLOR })
    .onClick(() => {
      this.onProductClick();
    })
  }

  @Builder
  ratingStars(rating: number) {
    Row() {
      ForEach([0, 1, 2, 3, 4], (index: number) => {
        Text('*')
          .fontSize(12)
          .fontColor(rating >= index + 1 ? '#FFB800' : AppConstants.TEXT_SECONDARY)
          .margin({ right: 1 })
      }, (item: string, index: number) => item)
    }
  }
}
