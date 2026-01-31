import { AppConstants } from 'commons_lib';

@Component
export struct OrderTabButton {
  @Prop label: string = '';
  @Prop count: number = 0;
  @Prop isSelected: boolean = false;
  onSelect: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.label)
          .fontSize(14)
          .fontColor(this.isSelected ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)

        if (this.count > 0) {
          Text(` (${this.count.toString()})`)
            .fontSize(12)
            .fontColor(this.isSelected ? AppConstants.PRIMARY_COLOR : AppConstants.TEXT_SECONDARY)
        }
      }

      Divider()
        .width('80%')
        .height(2)
        .backgroundColor(this.isSelected ? AppConstants.PRIMARY_COLOR : Color.Transparent)
        .margin({ top: 4 })
    }
    .width('45%')
    .padding(8)
    .onClick(() => {
      this.onSelect();
    })
  }
}

@Component
export struct OrderEmptyState {
  @Prop message: string = '';

  build() {
    Column() {
      Image($r('app.media.icon_orders'))
        .width(48)
        .height(48)
        .fillColor(AppConstants.TEXT_SECONDARY)
        .margin({ bottom: 12 })

      Text(this.message)
        .fontSize(14)
        .fontColor(AppConstants.TEXT_SECONDARY)
    }
    .width('100%')
    .height(200)
    .justifyContent(FlexAlign.Center)
  }
}
