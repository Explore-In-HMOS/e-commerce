import { AppConstants, Order, TrackingStep } from 'commons_lib';

@Component
export struct TrackingTimelinePage {
  @ObjectLink order: Order;
  onBack: () => void = () => {};

  build() {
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
          this.onBack();
        })

        Text('Track Shipment')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Column().width(32)
      }
      .width('100%')
      .padding(12)

      Row() {
        Column() {
          Text('Estimated Delivery')
            .fontSize(11)
            .fontColor(AppConstants.TEXT_SECONDARY)

          Text(this.order.estimatedDelivery)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.TEXT_PRIMARY)
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(12)
      .backgroundColor(AppConstants.SURFACE_COLOR)
      .borderRadius(12)
      .margin({ left: 8, right: 8 })

      Scroll() {
        Column() {
          ForEach(this.order.trackingSteps, (step: TrackingStep, index: number) => {
            Row() {
              Column() {
                Circle()
                  .width(12)
                  .height(12)
                  .fill(step.isCompleted ? AppConstants.SUCCESS_COLOR :
                    (step.isCurrent ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY))

                if (index < this.order.trackingSteps.length - 1) {
                  Divider()
                    .vertical(true)
                    .height(40)
                    .width(2)
                    .backgroundColor(step.isCompleted ? AppConstants.SUCCESS_COLOR : '#3D3D3D')
                }
              }
              .width(24)
              .alignItems(HorizontalAlign.Center)

              Column() {
                Text(step.title)
                  .fontSize(14)
                  .fontWeight(step.isCurrent ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(step.isCompleted || step.isCurrent ?
                    AppConstants.TEXT_PRIMARY : AppConstants.TEXT_SECONDARY)

                if (step.description) {
                  Text(step.description)
                    .fontSize(11)
                    .fontColor(AppConstants.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }

                if (step.timestamp) {
                  Text(step.timestamp)
                    .fontSize(10)
                    .fontColor(AppConstants.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })
              .padding({ bottom: index < this.order.trackingSteps.length - 1 ? 20 : 0 })
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          }, (item: string, index: number) => item)
        }
        .padding(12)
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }
}
