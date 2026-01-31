import { AppConstants, Order, OrderItem, OrderStatus } from 'commons_lib';

@Component
export struct OrderDetailPage {
  @Consume('pageInfos') pageInfos: NavPathStack;
  @Consume selectedOrder: Order | null;
  @Prop order?: Order;
  @Prop onBack?: () => void;
  @Prop onTrack?: () => void;
  @State displayOrder: Order | null = null;

  aboutToAppear(): void {
    this.displayOrder = this.order ?? this.selectedOrder;
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
        Button() {
          Image($r('app.media.icon_back'))
            .width(20)
            .height(20)
            .fillColor(AppConstants.TEXT_PRIMARY)
        }
        .width(32)
        .height(32)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
            if (this.onBack) {
              this.onBack();
            } else {
              this.pageInfos.pop();
            }
        })

          Text('Order Details')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Column().width(32)
        }
        .width('100%')
        .padding(12)

        Scroll() {
          Column() {
            if (!this.displayOrder) {
              Column() {
                Text('Order not found')
                  .fontSize(14)
                  .fontColor(AppConstants.TEXT_SECONDARY)
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            } else {
            Column() {
              Row() {
                Text('Status')
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)

                Text(this.displayOrder!.status)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.displayOrder!.getStatusColor())
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)

              Row() {
                Text('Order #')
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)

                Text(this.displayOrder!.orderNumber)
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_PRIMARY)
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ top: 8 })

              Row() {
                Text('Est. Delivery')
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_SECONDARY)

                Text(this.displayOrder!.estimatedDelivery)
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_PRIMARY)
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ top: 8 })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)

            if (this.displayOrder!.status !== OrderStatus.delivered &&
              this.displayOrder!.status !== OrderStatus.cancelled) {
              Button('Track Shipment')
                .width('100%')
                .height(40)
                .fontSize(14)
                .backgroundColor(AppConstants.PRIMARY_COLOR)
                .fontColor(Color.White)
                .borderRadius(20)
                .margin({ top: 12 })
                .onClick(() => {
                  if (this.onTrack) {
                    this.onTrack();
                  }
                })
            }

            Text(`Items (${this.displayOrder!.getItemCount().toString()})`)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppConstants.TEXT_PRIMARY)
              .width('100%')
              .margin({ top: 16, bottom: 8 })

            ForEach(this.displayOrder!.items, (item: OrderItem) => {
              Row() {
                Image(item.productImage)
                  .width(40)
                  .height(40)
                  .borderRadius(8)

                Column() {
                  Text(item.productName)
                    .fontSize(12)
                    .fontColor(AppConstants.TEXT_PRIMARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(`Qty: ${item.quantity.toString()}`)
                    .fontSize(11)
                    .fontColor(AppConstants.TEXT_SECONDARY)
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 8 })

                Text(`$${(item.price * item.quantity).toFixed(2)}`)
                  .fontSize(12)
                  .fontColor(AppConstants.TEXT_PRIMARY)
              }
              .width('100%')
              .padding(8)
              .backgroundColor(AppConstants.SURFACE_COLOR)
              .borderRadius(8)
              .margin({ bottom: 8 })
            }, (item: string, index: number) => item)

            Row() {
              Text('Total')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.TEXT_PRIMARY)

            Text(`$${this.displayOrder!.totalAmount.toFixed(2)}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.PRIMARY_COLOR)
          }
          .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .padding(12)
            .backgroundColor(AppConstants.SURFACE_COLOR)
            .borderRadius(12)
            .margin({ top: 8 })

          if (this.displayOrder!.status === OrderStatus.delivered) {
            Button('Reorder')
              .width('100%')
              .height(40)
              .fontSize(14)
              .backgroundColor(AppConstants.PRIMARY_COLOR)
              .fontColor(Color.White)
              .borderRadius(20)
              .margin({ top: 12 })
          }
          }
        }
        .padding(8)
      }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .padding({bottom: '15%'})
    }
    .hideTitleBar(true)
  }
}
