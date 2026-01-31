// Quick Action Widget for Watch Face
// Provides shortcuts to Search, Cart, and Orders

const quickActionStorage = new LocalStorage();

@Entry(quickActionStorage)
@Component
struct QuickActionWidget {
  @LocalStorageProp('cartCount') cartCount: number = 0;
  @LocalStorageProp('hasNotification') hasNotification: boolean = false;

  build() {
    Row() {
      // Search Button
      Column() {
        Image($r('app.media.icon_search'))
          .width(20)
          .height(20)
          .fillColor('#FFFFFF')

        Text('Search')
          .fontSize(8)
          .fontColor('#AAAAAA')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        postCardAction(this, {
          action: 'message',
          params: { action: 'search' }
        });
      })

      // Divider
      Divider()
        .vertical(true)
        .height('60%')
        .color('#333333')

      // Cart Button with Badge
      Column() {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image($r('app.media.icon_cart'))
            .width(20)
            .height(20)
            .fillColor('#FFFFFF')

          if (this.cartCount > 0) {
            Text(this.cartCount.toString())
              .fontSize(8)
              .fontColor('#FFFFFF')
              .backgroundColor('#FF6B00')
              .borderRadius(6)
              .width(12)
              .height(12)
              .textAlign(TextAlign.Center)
          }
        }

        Text('Cart')
          .fontSize(8)
          .fontColor('#AAAAAA')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        postCardAction(this, {
          action: 'message',
          params: { action: 'openCart' }
        });
      })

      // Divider
      Divider()
        .vertical(true)
        .height('60%')
        .color('#333333')

      // Orders Button with Notification Dot
      Column() {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image($r('app.media.icon_orders'))
            .width(20)
            .height(20)
            .fillColor('#FFFFFF')

          if (this.hasNotification) {
            Circle()
              .width(6)
              .height(6)
              .fill('#4CAF50')
          }
        }

        Text('Orders')
          .fontSize(8)
          .fontColor('#AAAAAA')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        postCardAction(this, {
          action: 'message',
          params: { action: 'openOrders' }
        });
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1A1A1A')
    .borderRadius(12)
    .padding(4)
  }
}
