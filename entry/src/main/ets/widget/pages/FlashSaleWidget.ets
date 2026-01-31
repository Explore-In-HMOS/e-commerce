// Flash Sale Countdown Widget for Watch Face
// Shows current flash sale with countdown timer

const flashSaleStorage = new LocalStorage();

@Entry(flashSaleStorage)
@Component
struct FlashSaleWidget {
  @LocalStorageProp('isActive') isActive: boolean = true;
  @LocalStorageProp('hoursRemaining') hoursRemaining: number = 2;
  @LocalStorageProp('minutesRemaining') minutesRemaining: number = 30;
  @LocalStorageProp('discountPercent') discountPercent: number = 50;
  @LocalStorageProp('productName') productName: string = 'Wireless Earbuds';
  @LocalStorageProp('salePrice') salePrice: string = '$44.99';
  @LocalStorageProp('originalPrice') originalPrice: string = '$89.99';

  build() {
    Column() {
      if (this.isActive) {
        // Flash Sale Active
        Column() {
          // Flash Sale Badge
          Row() {
            Text('FLASH')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')

            Text(' SALE')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B00')
          }

          // Countdown Timer
          Row() {
            this.timeBox(this.formatTime(this.hoursRemaining));
            Text(':')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .margin({ left: 2, right: 2 })
            this.timeBox(this.formatTime(this.minutesRemaining));
          }
          .margin({ top: 4 })

          // Product Info
          Text(this.productName)
            .fontSize(9)
            .fontColor('#AAAAAA')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 6 })

          // Price
          Row() {
            Text(this.salePrice)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B00')

            Text(this.originalPrice)
              .fontSize(9)
              .fontColor('#666666')
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 4 })
          }
          .margin({ top: 2 })

          // Discount Badge
          Text(`-${this.discountPercent}%`)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#F44336')
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .margin({ top: 4 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding(6)
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: { action: 'openFlashSale' }
          });
        })
      } else {
        // No Active Flash Sale
        Column() {
          Text('No Active Sale')
            .fontSize(10)
            .fontColor('#888888')

          Text('Check back soon!')
            .fontSize(9)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1A1A1A')
    .borderRadius(12)
  }

  @Builder
  timeBox(value: string) {
    Text(value)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor('#FFFFFF')
      .backgroundColor('#333333')
      .borderRadius(4)
      .width(24)
      .height(22)
      .textAlign(TextAlign.Center)
  }

  formatTime(value: number): string {
    return value < 10 ? `0${value}` : value.toString();
  }
}
