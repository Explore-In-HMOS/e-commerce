// Order Status Watch Face Complication / Widget
// Displays current order status with ETA on watch face

const orderStatusStorage = new LocalStorage();

@Entry(orderStatusStorage)
@Component
struct OrderStatusWidget {
  @LocalStorageProp('hasActiveOrder') hasActiveOrder: boolean = false;
  @LocalStorageProp('orderNumber') orderNumber: string = '';
  @LocalStorageProp('orderStatus') orderStatus: string = 'No Orders';
  @LocalStorageProp('statusColor') statusColor: string = '#666666';
  @LocalStorageProp('estimatedDelivery') estimatedDelivery: string = '';
  @LocalStorageProp('itemCount') itemCount: number = 0;
  @LocalStorageProp('progressPercent') progressPercent: number = 0;

  build() {
    Column() {
      if (this.hasActiveOrder) {
        // Active Order View
        Column() {
          // Status Icon and Text
          Row() {
            Circle()
              .width(8)
              .height(8)
              .fill(this.statusColor)

            Text(this.orderStatus)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.statusColor)
              .margin({ left: 4 })
          }

          // Order Number
          Text(this.orderNumber)
            .fontSize(10)
            .fontColor('#AAAAAA')
            .margin({ top: 4 })

          // Progress Bar
          Stack() {
            // Background
            Row()
              .width('100%')
              .height(4)
              .backgroundColor('#333333')
              .borderRadius(2)

            // Progress
            Row()
              .width(`${this.progressPercent}%`)
              .height(4)
              .backgroundColor(this.statusColor)
              .borderRadius(2)
          }
          .width('80%')
          .margin({ top: 8 })

          // ETA
          Row() {
            Text('ETA: ')
              .fontSize(10)
              .fontColor('#888888')

            Text(this.estimatedDelivery)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
          }
          .margin({ top: 6 })

          // Items count
          Text(`${this.itemCount} items`)
            .fontSize(9)
            .fontColor('#666666')
            .margin({ top: 2 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding(8)
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: { action: 'trackOrder' }
          });
        })
      } else {
        // No Active Order View
        Column() {
          Image($r('app.media.icon_orders'))
            .width(24)
            .height(24)
            .fillColor('#666666')

          Text('No active orders')
            .fontSize(10)
            .fontColor('#888888')
            .margin({ top: 4 })

          Text('Tap to shop')
            .fontSize(9)
            .fontColor('#FF6B00')
            .margin({ top: 2 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          postCardAction(this, {
            action: 'message',
            params: { action: 'openApp' }
          });
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1A1A1A')
    .borderRadius(12)
  }
}
