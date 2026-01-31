import { AppConstants, RawProduct } from 'commons_lib';

@Component
export struct ProductImageCard {
  @Prop productId: number = 0;
  @Prop productImages: string[] = [];
  @Prop discountRate: number = 0;
  @Prop isNewArrival: boolean = false;
  @Prop stockLabel: string = '';

  build() {
    Stack() {
      Swiper() {
        ForEach(this.productImages, (imageName: string) => {
          if (this.isVideoFile(imageName)) {
            Video({ src: $rawfile(`images/products/${this.productId}/${imageName}`) })
              .width('100%')
              .height(220)
              .objectFit(ImageFit.Contain)
              .controls(true)
              .autoPlay(false)
              .loop(true)
              .backgroundColor('#111318')
          } else {
            Image($rawfile(`images/products/${this.productId}/${imageName}`))
              .width('100%')
              .height(220)
              .objectFit(ImageFit.Contain)
              .backgroundColor('#111318')
          }
        }, (imageName: string) => imageName)
      }
      .width('100%')
      .height(220)
      .indicator(true)
      .loop(true)

      if (this.discountRate > 0) {
        Text(`-${this.discountRate}%`)
          .fontSize(12)
          .fontColor(AppConstants.DETAIL_DISCOUNT_TEXT)
          .backgroundColor(AppConstants.DETAIL_ACCENT_RED)
          .borderRadius(8)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .position({ x: 12, y: 12 })
      }

      if (this.isNewArrival) {
        Text('NEW')
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor(AppConstants.DETAIL_ACCENT_BLUE)
          .borderRadius(6)
          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
          .position({ x: 12, y: this.discountRate > 0 ? 46 : 12 })
      }

      if (this.stockLabel.length > 0) {
        Text(this.stockLabel)
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor(AppConstants.DETAIL_ACCENT_ORANGE)
          .borderRadius(6)
          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
          .position({ x: 12, y: this.isNewArrival ? 66 : 12 })
      }
    }
    .width('90%')
    .borderRadius(16)
    .backgroundColor(AppConstants.DETAIL_CARD)
    .border({ width: 1, color: AppConstants.DETAIL_CARD_BORDER })
    .margin({ top: 16, bottom: 20 })
  }

  private isVideoFile(fileName: string): boolean {
    return fileName.toLowerCase().endsWith('.mp4');
  }
}
