import { AppConstants, Order, OrderItem } from 'commons_lib';

@Component
export struct OrderCard {
  @ObjectLink order: Order;
  onTap: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.order.orderNumber)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppConstants.TEXT_PRIMARY)

        Text(this.order.status)
          .fontSize(10)
          .fontColor(Color.White)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(this.order.getStatusColor())
          .borderRadius(10)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Row() {
        ForEach(this.order.items.slice(0, 3), (item: OrderItem) => {
          Image(item.productImage)
            .width(32)
            .height(32)
            .borderRadius(6)
            .margin({ right: 4 })
        }, (item: string, index: number) => item)

        if (this.order.items.length > 3) {
          Text(`+${(this.order.items.length - 3).toString()}`)
            .fontSize(10)
            .fontColor(AppConstants.TEXT_SECONDARY)
        }
      }
      .width('100%')
      .margin({ top: 8 })

      Row() {
        Text(`$${this.order.totalAmount.toFixed(2)}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.PRIMARY_COLOR)

        Text(`ETA: ${this.order.estimatedDelivery}`)
          .fontSize(11)
          .fontColor(AppConstants.TEXT_SECONDARY)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppConstants.SURFACE_COLOR)
    .borderRadius(12)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onTap();
    })
  }
}
